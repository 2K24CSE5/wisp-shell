pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import qs.configs
import qs.services

Singleton {
  id: root
  property bool available: false
  property real brightness: 0.0
  property int pendingPercent: -1
  property var auxLights: []
  property var pendingAuxCommands: []
  property var pendingVerifyAux: null
  property bool ddcutilAvailable: false
  property bool ddcScanning: false
  property var externalDisplays: []
  property var pendingDdcQueries: []
  property int activeDdcQueryBus: -1
  property var pendingDdcSet: null
  property bool nightLightAvailable: false
  readonly property bool nightLightEnabled: Boolean(Config.nightLightEnabled)
  readonly property int nightLightTemp: Math.max(2500, Math.min(6000, Config.nightLightTemp || 4000))
  readonly property bool nightLightScheduleEnabled: Boolean(Config.nightLightScheduleEnabled)
  readonly property string nightLightStartTime: /^\d{2}:\d{2}$/.test(Config.nightLightStartTime || "") ? Config.nightLightStartTime : "20:00"
  readonly property string nightLightEndTime: /^\d{2}:\d{2}$/.test(Config.nightLightEndTime || "") ? Config.nightLightEndTime : "07:00"
  readonly property var nightLightTimeOptions: {
    const out = [];
    for (let h = 0; h < 24; h++) {
      const hh = (h < 10 ? "0" : "") + h;
      const val = hh + ":00";
      out.push({ value: val, label: val });
    }
    return out;
  }
  readonly property real nightLightRatio: Math.max(0.0, Math.min(1.0, (6000 - nightLightTemp) / 3500.0))
  readonly property int brightnessPercent: Math.round(brightness * 100)

  readonly property string iconName: {
    if (brightnessPercent < 34)
      return "brightness_low";
    if (brightnessPercent < 67)
      return "brightness_medium";
    return "brightness_high";
  }

  Component.onCompleted: {
    refresh();
    nightLightCheckProc.running = true;
  }

  function isUsefulAuxLed(deviceId: string): bool {
    const unsupported = Config.unsupportedAuxLights || {};
    if (unsupported[deviceId])
      return false;
    const lower = deviceId.toLowerCase();
    return lower.indexOf("kbd") !== -1
      || lower.indexOf("keyboard") !== -1
      || lower.indexOf("thinklight") !== -1
      || lower.indexOf("lid_logo_dot") !== -1;
  }

  function isBinaryAuxLed(deviceId: string, maxVal: int): bool {
    if (maxVal <= 1)
      return true;
    return deviceId.toLowerCase().indexOf("lid_logo_dot") !== -1;
  }

  function auxIconFor(deviceId: string): string {
    const lower = deviceId.toLowerCase();
    if (lower.indexOf("kbd") !== -1 || lower.indexOf("keyboard") !== -1)
      return "keyboard";
    if (lower.indexOf("thinklight") !== -1)
      return "flashlight_on";
    if (lower.indexOf("logo") !== -1)
      return "light_mode";
    return "lightbulb";
  }

  function formatAuxName(deviceId: string): string {
    const sep = deviceId.indexOf("::");
    const raw = sep !== -1 ? deviceId.slice(sep + 2) : deviceId;
    const lower = raw.toLowerCase();
    if (lower === "thinklight")
      return "ThinkLight";
    if (lower === "thinkvantage")
      return "ThinkVantage";
    if (lower === "kbd_backlight")
      return "Keyboard Backlight";

    const parts = raw.split(/[_:\-]+/).filter(p => p.length > 0);
    return parts.map(p => p.charAt(0).toUpperCase() + p.slice(1)).join(" ");
  }

  function refresh(): void {
    if (!queryProc.running)
      queryProc.running = true;
  }

  function applyNightLight(): void {
    if (!root.nightLightAvailable || !root.nightLightEnabled) {
      if (nightLightProc.running)
        nightLightProc.running = false;
      return;
    }
    const low = root.nightLightTemp;
    if (nightLightProc.running)
      nightLightProc.running = false;
    if (root.nightLightScheduleEnabled) {
      nightLightProc.command = ["wlsunset", "-t", String(low), "-T", "6500", "-s", root.nightLightStartTime, "-S", root.nightLightEndTime];
    } else {
      nightLightProc.command = ["wlsunset", "-t", String(low), "-T", String(low + 1)];
    }
    nightLightProc.running = true;
  }

  function toggleNightLightSchedule(): void {
    if (!root.nightLightAvailable)
      return;
    Config.saveSettings({
      nightLightScheduleEnabled: !root.nightLightScheduleEnabled
    });
    if (root.nightLightEnabled)
      nightLightApplyTimer.restart();
  }

  function setNightLightStartTime(timeStr: string): void {
    if (!/^\d{2}:\d{2}$/.test(String(timeStr || "")))
      return;
    Config.saveSettings({
      nightLightStartTime: String(timeStr)
    });
    if (root.nightLightEnabled && root.nightLightScheduleEnabled)
      nightLightApplyTimer.restart();
  }

  function setNightLightEndTime(timeStr: string): void {
    if (!/^\d{2}:\d{2}$/.test(String(timeStr || "")))
      return;
    Config.saveSettings({
      nightLightEndTime: String(timeStr)
    });
    if (root.nightLightEnabled && root.nightLightScheduleEnabled)
      nightLightApplyTimer.restart();
  }

  function toggleNightLight(): void {
    if (!root.nightLightAvailable)
      return;
    const next = !root.nightLightEnabled;
    Config.saveSettings({
      nightLightEnabled: next
    });
    if (next)
      applyNightLight();
    else if (nightLightProc.running)
      nightLightProc.running = false;
  }

  function setNightLightTemp(temp: int): void {
    const parsed = Math.round(Number(temp));
    if (!Number.isFinite(parsed))
      return;
    Config.saveSettings({
      nightLightTemp: Math.max(2500, Math.min(6000, parsed))
    });
    if (root.nightLightEnabled)
      nightLightApplyTimer.restart();
  }

  function setNightLightRatio(ratio: real): void {
    const clamped = Math.max(0.0, Math.min(1.0, ratio));
    const temp = Math.round((6000 - (clamped * 3500)) / 50) * 50;
    Config.saveSettings({
      nightLightTemp: Math.max(2500, Math.min(6000, temp))
    });
    if (root.nightLightEnabled)
      nightLightApplyTimer.restart();
  }

  function refreshAll(): void {
    refresh();
    scanExternalDisplays();
    if (!nightLightCheckProc.running)
      nightLightCheckProc.running = true;
  }

  function setBrightness(value: real): void {
    if (!root.available)
      return;
    const clamped = Math.max(0.01, Math.min(1.0, value));
    const pct = Math.round(clamped * 100);
    root.brightness = pct / 100.0;

    if (setProc.running) {
      root.pendingPercent = pct;
      return;
    }
    setProc.command = ["brightnessctl", "set", pct + "%"];
    setProc.running = true;
  }

  function updateLocalAux(deviceId: string, newCurrent: int, newMax: int): void {
    const next = [];
    for (let i = 0; i < root.auxLights.length; i++) {
      const item = root.auxLights[i];
      if (item.id === deviceId) {
        const safeMax = Math.max(1, newMax);
        const clamped = Math.max(0, Math.min(safeMax, newCurrent));
        const val = clamped / safeMax;
        next.push({
          id: item.id,
          name: item.name,
          icon: item.icon,
          max: safeMax,
          current: clamped,
          value: val,
          percent: Math.round(val * 100),
          isBinary: root.isBinaryAuxLed(item.id, safeMax)
        });
      } else {
        next.push(item);
      }
    }
    root.auxLights = next;
  }

  function markAuxUnsupported(deviceId: string): void {
    const next = Object.assign({}, Config.unsupportedAuxLights || {});
    next[deviceId] = true;
    Config.saveSettings({
      unsupportedAuxLights: next
    });
    root.auxLights = root.auxLights.filter(item => item.id !== deviceId);
  }

  function queueAuxCommand(deviceId: string, targetArg: string): void {
    const targetNum = parseInt(targetArg, 10);
    if (auxSetProc.running) {
      const filtered = root.pendingAuxCommands.filter(entry => entry.id !== deviceId);
      filtered.push({
        id: deviceId,
        arg: targetArg,
        target: isNaN(targetNum) ? -1 : targetNum
      });
      root.pendingAuxCommands = filtered;
      return;
    }
    auxSetProc.activeDeviceId = deviceId;
    auxSetProc.activeTarget = isNaN(targetNum) ? -1 : targetNum;
    auxSetProc.command = ["brightnessctl", "-d", deviceId, "set", targetArg];
    auxSetProc.running = true;
  }

  function setAuxBrightness(deviceId: string, value: real): void {
    for (let i = 0; i < root.auxLights.length; i++) {
      const item = root.auxLights[i];
      if (item.id !== deviceId)
        continue;
      const clamped = Math.max(0.0, Math.min(1.0, value));
      const targetVal = Math.round(clamped * item.max);
      updateLocalAux(deviceId, targetVal, item.max);
      queueAuxCommand(deviceId, String(targetVal));
      return;
    }
  }

  function toggleAuxLight(deviceId: string): void {
    for (let i = 0; i < root.auxLights.length; i++) {
      const item = root.auxLights[i];
      if (item.id !== deviceId)
        continue;
      const targetVal = item.current > 0 ? 0 : item.max;
      updateLocalAux(deviceId, targetVal, item.max);
      queueAuxCommand(deviceId, String(targetVal));
      return;
    }
  }

  function scanExternalDisplays(): void {
    if (ddcDetectProc.running || ddcQueryProc.running)
      return;
    root.ddcScanning = true;
    ddcDetectProc.buffer = "";
    ddcDetectProc.running = true;
  }

  function updateLocalExternal(bus: int, pct: int): void {
    const clamped = Math.max(0, Math.min(100, pct));
    const next = [];
    for (let i = 0; i < root.externalDisplays.length; i++) {
      const d = root.externalDisplays[i];
      if (d.bus === bus) {
        next.push({
          bus: d.bus,
          name: d.name,
          value: clamped / 100.0,
          percent: clamped
        });
      } else {
        next.push(d);
      }
    }
    root.externalDisplays = next;
  }

  function runNextDdcQuery(): void {
    if (root.pendingDdcQueries.length === 0) {
      root.activeDdcQueryBus = -1;
      root.ddcScanning = false;
      return;
    }
    const queue = root.pendingDdcQueries.slice();
    const bus = queue.shift();
    root.pendingDdcQueries = queue;
    root.activeDdcQueryBus = bus;
    ddcQueryProc.buffer = "";
    ddcQueryProc.command = ["ddcutil", "getvcp", "10", "--bus", String(bus), "--brief"];
    ddcQueryProc.running = true;
  }

  function setExternalBrightness(bus: int, value: real): void {
    const pct = Math.max(0, Math.min(100, Math.round(value * 100)));
    updateLocalExternal(bus, pct);

    if (ddcSetProc.running) {
      root.pendingDdcSet = {
        bus: bus,
        percent: pct
      };
      return;
    }
    ddcSetProc.command = ["ddcutil", "setvcp", "10", String(pct), "--bus", String(bus)];
    ddcSetProc.running = true;
  }

  Process {
    id: nightLightCheckProc
    command: ["sh", "-c", "command -v wlsunset >/dev/null && exit 0 || exit 1"]
    onExited: (exitCode, exitStatus) => {
      root.nightLightAvailable = (exitCode === 0);
      if (root.nightLightAvailable && root.nightLightEnabled && !nightLightProc.running)
        root.applyNightLight();
    }
  }

  Process {
    id: nightLightProc
    running: false
  }

  Process {
    id: queryProc
    command: ["brightnessctl", "-l", "-m"]

    property string buffer: ""

    stdout: SplitParser {
      onRead: data => {
        queryProc.buffer += data + "\n";
      }
    }

    onExited: (exitCode, exitStatus) => {
      const lines = queryProc.buffer.trim().split("\n");
      queryProc.buffer = "";

      if (exitCode !== 0 || lines.length === 0) {
        root.available = false;
        root.auxLights = [];
        return;
      }

      let foundBacklight = false;
      const foundAux = [];

      for (let i = 0; i < lines.length; i++) {
        const line = lines[i].trim();
        if (!line)
          continue;
        const parts = line.split(",");
        if (parts.length < 5)
          continue;

        const devId = parts[0];
        const devClass = parts[1];
        const current = parseInt(parts[2], 10);
        const pct = parseFloat(parts[3].replace("%", ""));
        const max = parseInt(parts[4], 10);

        if (devClass === "backlight" && !foundBacklight && !isNaN(pct)) {
          foundBacklight = true;
          root.available = true;
          root.brightness = Math.max(0.0, Math.min(1.0, pct / 100.0));
        } else if (devClass === "leds" && root.isUsefulAuxLed(devId) && !isNaN(current) && !isNaN(max) && max > 0) {
          const val = Math.max(0.0, Math.min(1.0, current / max));
          foundAux.push({
            id: devId,
            name: root.formatAuxName(devId),
            icon: root.auxIconFor(devId),
            max: max,
            current: current,
            value: val,
            percent: Math.round(val * 100),
            isBinary: root.isBinaryAuxLed(devId, max)
          });
        }
      }

      if (!foundBacklight)
        root.available = false;

      foundAux.sort((a, b) => {
        const aKbd = a.id.toLowerCase().indexOf("kbd") !== -1 ? 0 : 1;
        const bKbd = b.id.toLowerCase().indexOf("kbd") !== -1 ? 0 : 1;
        if (aKbd !== bKbd)
          return aKbd - bKbd;
        return a.name.localeCompare(b.name);
      });

      if (root.pendingVerifyAux !== null) {
        const verify = root.pendingVerifyAux;
        root.pendingVerifyAux = null;
        for (let i = 0; i < foundAux.length; i++) {
          const item = foundAux[i];
          if (item.id === verify.id) {
            const failedBinary = item.isBinary && ((verify.target > 0 && item.current === 0) || (verify.target === 0 && item.current > 0));
            if (failedBinary) {
              root.markAuxUnsupported(item.id);
              foundAux.splice(i, 1);
            }
            break;
          }
        }
      }

      root.auxLights = foundAux;
    }
  }

  Process {
    id: setProc
    running: false

    onExited: (exitCode, exitStatus) => {
      if (root.pendingPercent >= 0) {
        const nextPct = root.pendingPercent;
        root.pendingPercent = -1;
        setProc.command = ["brightnessctl", "set", nextPct + "%"];
        setProc.running = true;
      } else {
        root.refresh();
      }
    }
  }

  Process {
    id: auxSetProc
    running: false

    property string activeDeviceId: ""
    property int activeTarget: -1

    onExited: (exitCode, exitStatus) => {
      if (exitCode !== 0 && auxSetProc.activeDeviceId.length > 0) {
        root.markAuxUnsupported(auxSetProc.activeDeviceId);
      } else if (auxSetProc.activeDeviceId.length > 0 && auxSetProc.activeTarget >= 0) {
        root.pendingVerifyAux = {
          id: auxSetProc.activeDeviceId,
          target: auxSetProc.activeTarget
        };
      }

      if (root.pendingAuxCommands.length > 0) {
        const queue = root.pendingAuxCommands.slice();
        const nextCmd = queue.shift();
        root.pendingAuxCommands = queue;
        auxSetProc.activeDeviceId = nextCmd.id;
        auxSetProc.activeTarget = nextCmd.target;
        auxSetProc.command = ["brightnessctl", "-d", nextCmd.id, "set", nextCmd.arg];
        auxSetProc.running = true;
      } else {
        auxSetProc.activeDeviceId = "";
        auxSetProc.activeTarget = -1;
        root.refresh();
      }
    }
  }

  Process {
    id: ddcDetectProc
    command: ["sh", "-c", "command -v ddcutil >/dev/null && ddcutil detect --brief || exit 127"]

    property string buffer: ""

    stdout: SplitParser {
      onRead: data => {
        ddcDetectProc.buffer += data + "\n";
      }
    }

    onExited: (exitCode, exitStatus) => {
      const output = ddcDetectProc.buffer;
      ddcDetectProc.buffer = "";

      if (exitCode !== 0) {
        root.ddcutilAvailable = false;
        root.externalDisplays = [];
        root.pendingDdcQueries = [];
        root.ddcScanning = false;
        return;
      }

      root.ddcutilAvailable = true;

      const lines = output.split("\n");
      const displays = [];
      let inValidDisplay = false;
      let currentBus = -1;
      let currentName = "";
      let currentConnector = "";

      const flushDisplay = () => {
        const isInternal = currentConnector.toLowerCase().indexOf("edp") !== -1;
        if (inValidDisplay && currentBus >= 0 && !isInternal) {
          displays.push({
            bus: currentBus,
            name: currentName.length > 0 ? currentName : ("Display " + (displays.length + 1)),
            value: 0.5,
            percent: 50
          });
        }
        inValidDisplay = false;
        currentBus = -1;
        currentName = "";
        currentConnector = "";
      };

      for (let i = 0; i < lines.length; i++) {
        const line = lines[i].trim();
        if (line.indexOf("Display ") === 0) {
          flushDisplay();
          inValidDisplay = true;
        } else if (line.indexOf("Invalid display") === 0) {
          flushDisplay();
          inValidDisplay = false;
        } else if (line.indexOf("I2C bus:") === 0) {
          const busMatch = line.match(/i2c-(\d+)/);
          if (busMatch)
            currentBus = parseInt(busMatch[1], 10);
        } else if (line.indexOf("DRM connector:") === 0) {
          currentConnector = line.replace("DRM connector:", "").trim();
        } else if (line.indexOf("Monitor:") === 0) {
          const rawMonitor = line.replace("Monitor:", "").trim();
          const parts = rawMonitor.split(":").map(p => p.trim()).filter(p => p.length > 0);
          if (parts.length >= 2)
            currentName = parts[1];
          else if (parts.length === 1)
            currentName = parts[0];
          else
            currentName = "";
        }
      }
      flushDisplay();

      root.externalDisplays = displays;
      root.pendingDdcQueries = displays.map(d => d.bus);
      root.runNextDdcQuery();
    }
  }

  Process {
    id: ddcQueryProc
    running: false

    property string buffer: ""

    stdout: SplitParser {
      onRead: data => {
        ddcQueryProc.buffer += data + "\n";
      }
    }

    onExited: (exitCode, exitStatus) => {
      const text = ddcQueryProc.buffer.trim();
      ddcQueryProc.buffer = "";

      if (exitCode === 0 && root.activeDdcQueryBus >= 0) {
        const match = text.match(/VCP\s+10\s+C\s+(\d+)\s+(\d+)/i);
        if (match) {
          const cur = parseInt(match[1], 10);
          const max = parseInt(match[2], 10);
          if (!isNaN(cur) && !isNaN(max) && max > 0)
            root.updateLocalExternal(root.activeDdcQueryBus, Math.round((cur / max) * 100));
        }
      }

      root.runNextDdcQuery();
    }
  }

  Process {
    id: ddcSetProc
    running: false

    onExited: (exitCode, exitStatus) => {
      if (root.pendingDdcSet !== null) {
        const nextSet = root.pendingDdcSet;
        root.pendingDdcSet = null;
        ddcSetProc.command = ["ddcutil", "setvcp", "10", String(nextSet.percent), "--bus", String(nextSet.bus)];
        ddcSetProc.running = true;
      }
    }
  }

  Timer {
    id: nightLightApplyTimer
    interval: 150
    repeat: false
    onTriggered: root.applyNightLight()
  }

  Timer {
    id: pollTimer
    interval: 2000
    repeat: true
    running: QuickSettingsService.isOpen && (QuickSettingsService.activePopup === "" || QuickSettingsService.activePopup === "brightness")
    onTriggered: root.refresh()
  }

  Connections {
    target: Config
    function onUnsupportedAuxLightsChanged(): void {
      const unsupported = Config.unsupportedAuxLights || {};
      root.auxLights = root.auxLights.filter(item => !unsupported[item.id]);
    }
  }

  Connections {
    target: QuickSettingsService
    function onIsOpenChanged() {
      if (QuickSettingsService.isOpen)
        root.refresh();
    }
  }
}
