pragma Singleton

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
  property real preDimBrightness: -1
  readonly property int effectiveAutoLockMinutes: (BatteryService.onBattery && Config.idleBatteryAutoLockMinutes > 0) ? Config.idleBatteryAutoLockMinutes : Config.idleAutoLockMinutes
  readonly property int effectiveSuspendMinutes: (BatteryService.onBattery && Config.idleBatterySuspendMinutes > 0) ? Config.idleBatterySuspendMinutes : Config.idleSuspendMinutes
  readonly property bool active: effectiveAutoLockMinutes > 0 && !keepAwake && monitorsReady
  readonly property int autoLockSeconds: Math.max(30, effectiveAutoLockMinutes * 60)
  readonly property int fadeDurationMs: Math.max(0, Config.idleFadeSeconds) * 1000
  readonly property int dpmsDelayMs: 1500
  readonly property int baseSuspendSeconds: Math.max(60, effectiveSuspendMinutes * 60)
  readonly property int minSuspendAfterLockSeconds: autoLockSeconds + Math.max(0, Config.idleFadeSeconds) + Math.ceil(dpmsDelayMs / 1000) + 5
  readonly property int effectiveSuspendSeconds: effectiveAutoLockMinutes > 0 ? Math.max(baseSuspendSeconds, minSuspendAfterLockSeconds) : baseSuspendSeconds

  function applyPreLockDim(): void {
    if (!Config.idleDimBeforeLock || !BrightnessService.available || preDimBrightness >= 0)
      return;
    preDimBrightness = BrightnessService.brightness;
    if (preDimBrightness > 0.12)
      BrightnessService.setBrightness(0.12);
  }

  function restorePreLockDim(): void {
    if (preDimBrightness < 0)
      return;
    const target = preDimBrightness;
    preDimBrightness = -1;
    if (BrightnessService.available)
      BrightnessService.setBrightness(target);
  }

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
    restorePreLockDim();
    clearIdleState();
    powerOnMonitors();
  }

  function lockForSuspend(): void {
    if (!Config.lockOnSuspend)
      return;
    clearIdleState();
    if (!LockscreenService.locked)
      LockscreenService.lock();
  }

  function wakeFromSuspend(): void {
    restorePreLockDim();
    clearIdleState();
    powerOnMonitors();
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

  function setPowerButtonAction(action: string): void {
    const allowed = ["suspend", "lock", "poweroff", "ignore"];
    if (allowed.indexOf(action) === -1 || powerKeyProc.running || action === Config.powerButtonAction)
      return;
    powerKeyProc.pendingAction = action;
    ModalService.beginFocusSuppress();
    const content = "[Login]\nHandlePowerKey=" + action + "\n";
    powerKeyProc.command = ["pkexec", "sh", "-c", "mkdir -p /etc/systemd/logind.conf.d && printf '%s' \"$1\" > /etc/systemd/logind.conf.d/wisp-power.conf && systemctl reload-or-restart systemd-logind", "sh", content];
    powerKeyProc.running = true;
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
    id: powerKeyProc
    property string pendingAction: ""
    running: false
    onExited: exitCode => {
      ModalService.endFocusSuppress();
      if (exitCode === 0 && powerKeyProc.pendingAction.length > 0)
        Config.saveSettings({ powerButtonAction: powerKeyProc.pendingAction });
      powerKeyProc.pendingAction = "";
    }
  }

  Process {
    id: logindMonitor
    running: Config.lockOnSuspend || (BatteryService.available && Config.lidCloseAction !== "nothing")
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
            if (Config.lidCloseAction === "nothing")
              return;
            if (Config.lidCloseAction === "lock") {
              root.lockForSuspend();
              if (Quickshell.screens.length <= 1)
                root.powerOffMonitors();
            } else {
              root.lockForSuspend();
              if (Quickshell.screens.length <= 1)
                root.powerOffMonitors();
              if (!root.keepAwake)
                suspendDelayTimer.restart();
            }
          } else if (line.indexOf("false") !== -1) {
            root.wakeFromSuspend();
          }
        }
      }
    }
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

  Connections {
    target: Config
    function onIdleAutoLockMinutesChanged() {
      root.resetMonitors();
    }
    function onIdleFadeSecondsChanged() {
      if (root.effectiveSuspendMinutes > 0)
        root.resetMonitors();
    }
    function onIdleSuspendMinutesChanged() {
      root.resetMonitors();
    }
    function onIdleBatteryAutoLockMinutesChanged() {
      root.resetMonitors();
    }
    function onIdleBatterySuspendMinutesChanged() {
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
          root.applyPreLockDim();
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
    enabled: root.effectiveSuspendMinutes > 0 && !root.keepAwake && root.monitorsReady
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
