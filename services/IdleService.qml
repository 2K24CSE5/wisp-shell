pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.configs
import qs.services

Singleton {
  id: root

  property bool keepAwake: false
  property bool monitorsReady: true
  property bool dimming: false
  property bool screenBlanked: false
  property bool monitorsPoweredOff: false
  property bool blankWakeArmed: false
  readonly property bool active: Config.idleAutoLockMinutes > 0 && !keepAwake && monitorsReady
  readonly property int autoLockSeconds: Math.max(30, Config.idleAutoLockMinutes * 60)
  readonly property int fadeDurationMs: Math.max(0, Config.idleFadeSeconds) * 1000
  readonly property int dpmsDelayMs: 1500
  readonly property int baseSuspendSeconds: Math.max(60, Config.idleSuspendMinutes * 60)
  readonly property int minSuspendAfterLockSeconds: autoLockSeconds + Math.max(0, Config.idleFadeSeconds) + Math.ceil(dpmsDelayMs / 1000) + 5
  readonly property int effectiveSuspendSeconds: Config.idleAutoLockMinutes > 0 ? Math.max(baseSuspendSeconds, minSuspendAfterLockSeconds) : baseSuspendSeconds

  function stopTimers(): void {
    lockAfterFadeTimer.stop();
    dpmsOffTimer.stop();
    blankWakeArmTimer.stop();
    suspendDelayTimer.stop();
  }

  function clearIdleState(): void {
    stopTimers();
    blankWakeArmed = false;
    screenBlanked = false;
    dimming = false;
  }

  function powerOffMonitors(): void {
    monitorsPoweredOff = true;
    if (!dpmsOffProc.running)
      dpmsOffProc.running = true;
  }

  function powerOnMonitors(): void {
    if (!monitorsPoweredOff)
      return;
    monitorsPoweredOff = false;
    if (!dpmsOnProc.running)
      dpmsOnProc.running = true;
  }

  function enterBlankedLocked(): void {
    if (LockscreenService.locked)
      return;
    root.blankWakeArmed = false;
    root.screenBlanked = true;
    root.dimming = false;
    LockscreenService.lock();
    blankWakeArmTimer.restart();
    dpmsOffTimer.restart();
  }

  function wake(): void {
    if (screenBlanked && !blankWakeArmed)
      return;
    clearIdleState();
    powerOnMonitors();
  }

  Process {
    id: dpmsOffProc
    command: ["niri", "msg", "action", "power-off-monitors"]
  }

  Process {
    id: dpmsOnProc
    command: ["niri", "msg", "action", "power-on-monitors"]
  }

  Process {
    id: suspendProc
    command: ["systemctl", "suspend"]
  }

  Process {
    id: logindMonitor
    running: Config.lockOnSuspend
    command: ["gdbus", "monitor", "--system", "--dest", "org.freedesktop.login1", "--object-path", "/org/freedesktop/login1"]
    stdout: SplitParser {
      onRead: data => {
        const line = data.trim();
        if (line.indexOf("PrepareForSleep") !== -1) {
          if (line.indexOf("true") !== -1)
            root.lockForSuspend();
          else if (line.indexOf("false") !== -1)
            root.wakeFromSuspend();
        } else if (line.indexOf("LidClosed") !== -1) {
          if (line.indexOf("true") !== -1) {
            root.lockForSuspend();
            if (Quickshell.screens.length <= 1)
              root.powerOffMonitors();
          } else if (line.indexOf("false") !== -1) {
            root.wakeFromSuspend();
          }
        }
      }
    }
  }

  function lockForSuspend(): void {
    if (!Config.lockOnSuspend)
      return;
    clearIdleState();
    if (!LockscreenService.locked)
      LockscreenService.lock();
  }

  function wakeFromSuspend(): void {
    clearIdleState();
    powerOnMonitors();
  }

  Timer {
    id: resetTimer
    interval: 50
    repeat: false
    onTriggered: root.monitorsReady = true
  }

  Timer {
    id: blankWakeArmTimer
    interval: 600
    repeat: false
    onTriggered: {
      if (root.screenBlanked)
        root.blankWakeArmed = true;
    }
  }

  Timer {
    id: lockAfterFadeTimer
    interval: root.fadeDurationMs
    repeat: false
    onTriggered: {
      if (root.dimming && !LockscreenService.locked)
        root.enterBlankedLocked();
    }
  }

  Timer {
    id: dpmsOffTimer
    interval: root.dpmsDelayMs
    repeat: false
    onTriggered: {
      if (root.screenBlanked && LockscreenService.locked && !root.keepAwake)
        root.powerOffMonitors();
    }
  }

  Timer {
    id: suspendDelayTimer
    interval: 250
    repeat: false
    onTriggered: {
      if (!root.keepAwake && !suspendProc.running)
        suspendProc.running = true;
    }
  }

  function resetMonitors(): void {
    clearIdleState();
    powerOnMonitors();
    root.monitorsReady = false;
    resetTimer.restart();
  }

  function toggleKeepAwake(): void {
    keepAwake = !keepAwake;
    if (keepAwake) {
      blankWakeArmed = true;
      wake();
    }
  }

  Connections {
    target: Config
    function onIdleAutoLockMinutesChanged() {
      root.resetMonitors();
    }
    function onIdleFadeSecondsChanged() {
      if (Config.idleSuspendMinutes > 0)
        root.resetMonitors();
    }
    function onIdleSuspendMinutesChanged() {
      root.resetMonitors();
    }
  }

  IdleMonitor {
    id: dimMonitor
    enabled: root.active && !LockscreenService.locked
    timeout: root.autoLockSeconds
    respectInhibitors: true
    onIsIdleChanged: {
      if (isIdle && !LockscreenService.locked) {
        if (Config.idleFadeSeconds > 0) {
          root.dimming = true;
          lockAfterFadeTimer.restart();
        } else {
          root.enterBlankedLocked();
        }
      } else if (!isIdle && root.dimming) {
        root.wake();
      }
    }
  }

  IdleMonitor {
    id: wakeMonitor
    enabled: root.screenBlanked ? root.blankWakeArmed : (root.dimming || root.monitorsPoweredOff)
    timeout: 1
    respectInhibitors: false
    onIsIdleChanged: {
      if (!isIdle)
        root.wake();
    }
  }

  IdleMonitor {
    id: suspendMonitor
    enabled: Config.idleSuspendMinutes > 0 && !root.keepAwake && root.monitorsReady
    timeout: root.effectiveSuspendSeconds
    respectInhibitors: true
    onIsIdleChanged: {
      if (isIdle && !root.keepAwake && !root.dimming) {
        if (Config.lockOnSuspend && !LockscreenService.locked) {
          root.lockForSuspend();
          suspendDelayTimer.restart();
        } else if (!suspendProc.running) {
          suspendProc.running = true;
        }
      } else if (!isIdle) {
        suspendDelayTimer.stop();
      }
    }
  }

  IpcHandler {
    target: "idle"

    function toggleKeepAwake(): void {
      root.toggleKeepAwake();
    }

    function isKeepAwake(): bool {
      return root.keepAwake;
    }
  }
}
