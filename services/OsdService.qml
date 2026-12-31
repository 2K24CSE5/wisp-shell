pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

Singleton {
  id: root
  property bool visible: false
  property bool ready: false
  property bool pendingBrightnessOsd: false
  property string kind: "volume"
  property string icon: "volume_up"
  property real value: 0.0
  property bool muted: false
  property string valueText: "0%"
  property string capsLedPath: ""
  property string numLedPath: ""
  property int lastCapsState: -1
  property int lastNumState: -1
  readonly property bool capsLockOn: lastCapsState === 1

  function show(nextKind: string, nextIcon: string, nextValue: real, nextMuted: bool, nextText: string): void {
    if (!root.ready || QuickSettingsService.isOpen || SettingsService.isOpen)
      return;
    root.kind = nextKind;
    root.icon = nextIcon;
    root.value = Math.max(0.0, Math.min(1.0, Number(nextValue) || 0));
    root.muted = Boolean(nextMuted);
    root.valueText = nextText;
    root.visible = true;
    hideTimer.restart();
  }

  function showVolume(): void {
    const normalized = AudioService.maxVolume > 0 ? (AudioService.volume / AudioService.maxVolume) : 0.0;
    root.show("volume", AudioService.iconName, normalized, AudioService.muted, AudioService.muted ? "Muted" : (AudioService.volumePercent + "%"));
  }

  function showMic(): void {
    root.show("mic", AudioService.sourceIconName, AudioService.sourceVolume, AudioService.sourceMuted, AudioService.sourceMuted ? "Muted" : (AudioService.sourceVolumePercent + "%"));
  }

  function showToggle(nextIcon: string, nextText: string, active: bool): void {
    togglePriorityTimer.restart();
    root.show("toggle", nextIcon, active ? 1.0 : 0.0, !active, nextText);
  }

  function showBrightness(): void {
    root.pendingBrightnessOsd = false;
    brightnessFallbackTimer.stop();
    root.show("brightness", BrightnessService.iconName, BrightnessService.brightness, false, BrightnessService.brightnessPercent + "%");
  }

  function showExternalBrightness(bus: int): void {
    const list = BrightnessService.externalDisplays || [];
    const target = list.find(d => d.bus === bus) || list[0];
    if (!target)
      return;
    root.show("brightness", "monitor", target.value, false, target.percent + "%");
  }

  function checkLockLed(kindName: string): void {
    const isCaps = kindName === "caps";
    const fv = isCaps ? capsFile : numFile;
    if (!fv.path || fv.path.length === 0)
      return;
    fv.reload();
    const v = parseInt(fv.text().trim(), 10);
    if (v !== 0 && v !== 1)
      return;
    const on = v === 1;
    if (isCaps)
      root.showToggle("keyboard_capslock", on ? "Caps On" : "Caps Off", on);
    else
      root.showToggle("dialpad", on ? "Num On" : "Num Off", on);
  }

  function refreshAndShowBrightness(): void {
    root.pendingBrightnessOsd = true;
    BrightnessService.refresh();
    brightnessFallbackTimer.restart();
  }

  Process {
    id: detectLedsProc
    running: true
    command: ["sh", "-c", "c=''; n=''; for f in /sys/class/leds/*capslock*/brightness; do [ -r \"$f\" ] && c=\"$f\" && break; done; for f in /sys/class/leds/*numlock*/brightness; do [ -r \"$f\" ] && n=\"$f\" && break; done; printf '%s|%s\\n' \"$c\" \"$n\""]
    stdout: SplitParser {
      onRead: data => {
        const parts = data.trim().split("|");
        if (parts.length >= 1 && parts[0])
          root.capsLedPath = parts[0];
        if (parts.length >= 2 && parts[1])
          root.numLedPath = parts[1];
      }
    }
  }

  FileView {
    id: capsFile
    path: root.capsLedPath
    onLoaded: {
      const v = parseInt(text().trim(), 10);
      if (v !== 0 && v !== 1)
        return;
      if (root.lastCapsState !== -1 && root.lastCapsState !== v && root.ready)
        root.showToggle("keyboard_capslock", v === 1 ? "Caps On" : "Caps Off", v === 1);
      root.lastCapsState = v;
    }
  }

  FileView {
    id: numFile
    path: root.numLedPath
    onLoaded: {
      const v = parseInt(text().trim(), 10);
      if (v !== 0 && v !== 1)
        return;
      if (root.lastNumState !== -1 && root.lastNumState !== v && root.ready)
        root.showToggle("dialpad", v === 1 ? "Num On" : "Num Off", v === 1);
      root.lastNumState = v;
    }
  }

  Timer {
    id: togglePriorityTimer
    interval: 1800
    repeat: false
  }

  Timer {
    id: lockPollTimer
    interval: 250
    repeat: true
    running: root.capsLedPath.length > 0 || root.numLedPath.length > 0
    onTriggered: {
      if (root.capsLedPath.length > 0)
        capsFile.reload();
      if (root.numLedPath.length > 0)
        numFile.reload();
    }
  }

  Timer {
    id: brightnessFallbackTimer
    interval: 220
    repeat: false
    onTriggered: {
      if (root.pendingBrightnessOsd)
        root.showBrightness();
    }
  }

  Timer {
    id: startupGuard
    interval: 600
    running: true
    onTriggered: root.ready = true
  }

  Timer {
    id: hideTimer
    interval: 1600
    repeat: false
    onTriggered: root.visible = false
  }

  Connections {
    target: AudioService
    function onVolumeChanged(): void {
      if (togglePriorityTimer.running)
        return;
      root.showVolume();
    }
    function onMutedChanged(): void {
      if (togglePriorityTimer.running)
        return;
      root.showVolume();
    }
    function onSourceVolumeChanged(): void {
      if (togglePriorityTimer.running)
        return;
      root.showMic();
    }
    function onSourceMutedChanged(): void {
      if (togglePriorityTimer.running)
        return;
      root.showMic();
    }
  }

  Connections {
    target: BrightnessService
    function onBrightnessChanged(): void {
      root.showBrightness();
    }
  }

  Connections {
    target: NetworkService
    function onWifiEnabledChanged(): void {
      const enabled = NetworkService.wifiEnabled;
      root.showToggle(enabled ? "wifi" : "wifi_off", enabled ? "On" : "Off", enabled);
    }
  }

  Connections {
    target: BluetoothService
    function onPoweredChanged(): void {
      const powered = BluetoothService.powered;
      root.showToggle(powered ? "bluetooth" : "bluetooth_disabled", powered ? "On" : "Off", powered);
    }
    function onConnectedChanged(): void {
      if (!BluetoothService.powered)
        return;
      const connected = BluetoothService.connected;
      root.showToggle(connected ? "bluetooth_connected" : "bluetooth", connected ? "Connected" : "Disconnected", connected);
    }
  }

  Connections {
    target: NotificationService
    function onDoNotDisturbChanged(): void {
      if (NotificationService.centerOpen)
        return;
      const dnd = NotificationService.doNotDisturb;
      root.showToggle(dnd ? "notifications_off" : "notifications_active", dnd ? "DND On" : "DND Off", dnd);
    }
  }

  Connections {
    target: IdleService
    function onKeepAwakeChanged(): void {
      const awake = IdleService.keepAwake;
      root.showToggle("coffee", awake ? "Keep Awake" : "Idle On", awake);
    }
  }

  IpcHandler {
    target: "osd"

    function volume(): void {
      root.showVolume();
    }

    function mic(): void {
      root.showMic();
    }

    function brightness(): void {
      root.refreshAndShowBrightness();
    }

    function externalBrightness(bus: int): void {
      root.showExternalBrightness(bus);
    }

    function caps(): void {
      root.checkLockLed("caps");
    }

    function num(): void {
      root.checkLockLed("num");
    }

    function hide(): void {
      root.visible = false;
    }
  }
}
