pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import qs.configs
import qs.services

Singleton {
  id: root
  property bool isOpen: false
  property rect anchorRect: Qt.rect(0, 0, 0, 0)
  readonly property var dispDev: UPower.displayDevice

  readonly property var physicalBatteries: {
    const devs = UPower.devices ? UPower.devices.values : [];
    const out = [];
    for (let i = 0; i < devs.length; ++i) {
      const d = devs[i];
      if (d && d.isLaptopBattery && d.isPresent)
        out.push(d);
    }
    return out;
  }

  readonly property var physicalBattery: physicalBatteries.length > 0 ? physicalBatteries[0] : null

  readonly property var primaryBattery: {
    if (dispDev && dispDev.isLaptopBattery && dispDev.isPresent)
      return dispDev;
    return physicalBattery;
  }

  readonly property var peripheralDevices: {
    const devs = UPower.devices ? UPower.devices.values : [];
    const out = [];
    const seen = new Set();
    for (let i = 0; i < devs.length; ++i) {
      const d = devs[i];
      if (!d || !d.isPresent || d.isLaptopBattery)
        continue;
      if (d === dispDev)
        continue;
      if (d.type === UPowerDeviceType.LinePower || d.type === UPowerDeviceType.Battery)
        continue;
      const raw = Number(d.percentage);
      if (Number.isNaN(raw) || raw < 0)
        continue;
      const pct = Math.max(0, Math.min(100, Math.round(raw <= 1.0 ? raw * 100.0 : raw)));
      const isCharging = Number(d.state) === UPowerDeviceState.Charging;
      const rawName = (d.model && d.model.trim().length > 0) ? d.model.trim() : "Connected Device";
      seen.add(rawName.toLowerCase());
      out.push({
        name: rawName,
        icon: root.peripheralIconFor(d),
        percentage: pct,
        charging: isCharging,
        isLow: pct > 0 && pct <= Config.batteryLowThreshold
      });
    }

    const btDevs = BluetoothService.devices || [];
    for (let i = 0; i < btDevs.length; ++i) {
      const b = btDevs[i];
      if (!b || !b.connected || !b.batteryAvailable || typeof b.battery !== "number" || Number.isNaN(b.battery))
        continue;
      const name = BluetoothService.deviceLabel(b).trim();
      if (!name || seen.has(name.toLowerCase()))
        continue;
      const pct = Math.max(0, Math.min(100, Math.round(b.battery <= 1.0 ? b.battery * 100 : b.battery)));
      seen.add(name.toLowerCase());
      out.push({
        name: name,
        icon: BluetoothService.deviceIcon(b),
        percentage: pct,
        charging: false,
        isLow: pct > 0 && pct <= Config.batteryLowThreshold
      });
    }
    return out;
  }

  readonly property bool available: primaryBattery !== null
  readonly property real rawPercentage: primaryBattery ? Number(primaryBattery.percentage) : 0
  readonly property int deviceState: primaryBattery ? Number(primaryBattery.state) : UPowerDeviceState.Unknown
  readonly property bool charging: available && deviceState === UPowerDeviceState.Charging
  readonly property bool discharging: available && deviceState === UPowerDeviceState.Discharging
  readonly property bool fullyCharged: available && deviceState === UPowerDeviceState.FullyCharged
  readonly property bool onBattery: Boolean(UPower.onBattery)

  readonly property int percentage: {
    if (!available) {
      return 0;
    }
    const raw = root.rawPercentage;
    if (typeof raw !== "number" || Number.isNaN(raw)) {
      return 0;
    }
    const pct = raw <= 1.0 ? raw * 100.0 : raw;
    return Math.max(0, Math.min(100, Math.round(pct)));
  }

  readonly property bool isLow: available && discharging && percentage > 0 && percentage <= Config.batteryLowThreshold
  readonly property bool isWarning: available && !charging && percentage > Config.batteryLowThreshold && percentage <= Config.batteryWarningThreshold
  property bool lowNotified: false
  property var notifiedPeripheralKeys: ({})
  property string upowerBatteryPath: ""
  property bool chargeLimitSupported: false
  property bool chargeLimitEnabled: false
  property int chargeLimitEnd: 80
  property string chargeLimitError: ""
  property var queuedChargeLimitEnabled: null
  property int previousProfileBeforeAutoSaver: -1

  function evaluateAutoPowerSaver(): void {
    if (!available || !Config.autoPowerSaverEnabled)
      return;
    if (discharging && percentage > 0 && percentage <= Config.autoPowerSaverThreshold) {
      if (powerProfile !== PowerProfile.PowerSaver) {
        previousProfileBeforeAutoSaver = powerProfile;
        setPowerProfile(PowerProfile.PowerSaver);
      }
    } else if (charging && previousProfileBeforeAutoSaver !== -1) {
      setPowerProfile(previousProfileBeforeAutoSaver);
      previousProfileBeforeAutoSaver = -1;
    }
  }

  function setChargeLimitEnabled(enabled: bool): void {
    if (!chargeLimitSupported || upowerBatteryPath.length === 0)
      return;
    chargeLimitError = "";
    if (chargeLimitSetProc.running) {
      root.chargeLimitEnabled = enabled;
      root.queuedChargeLimitEnabled = enabled;
      return;
    }
    chargeLimitSetProc.previousEnabled = root.chargeLimitEnabled;
    chargeLimitSetProc.pendingEnabled = enabled;
    root.chargeLimitEnabled = enabled;
    root.queuedChargeLimitEnabled = null;
    chargeLimitSetProc.command = ["busctl", "call", "org.freedesktop.UPower", upowerBatteryPath, "org.freedesktop.UPower.Device", "EnableChargeThreshold", "b", enabled ? "true" : "false"];
    chargeLimitSetProc.running = true;
  }

  function refreshChargeLimit(): void {
    if (chargeLimitDetectProc.running || chargeLimitSetProc.running || root.queuedChargeLimitEnabled !== null)
      return;
    if (root.upowerBatteryPath.length > 0) {
      chargeLimitDetectProc.command = ["sh", "-c", "printf 'PATH=%s\\n' \"$1\"; busctl --no-pager get-property org.freedesktop.UPower \"$1\" org.freedesktop.UPower.Device ChargeThresholdSupported ChargeThresholdEnabled ChargeEndThreshold 2>/dev/null", "sh", root.upowerBatteryPath];
    } else {
      chargeLimitDetectProc.command = ["sh", "-c", "path=$(busctl --no-pager call org.freedesktop.UPower /org/freedesktop/UPower org.freedesktop.UPower EnumerateDevices 2>/dev/null | grep -oE '/org/freedesktop/UPower/devices/battery_[^\" ]+' | head -n1); [ -n \"$path\" ] && { printf 'PATH=%s\\n' \"$path\"; busctl --no-pager get-property org.freedesktop.UPower \"$path\" org.freedesktop.UPower.Device ChargeThresholdSupported ChargeThresholdEnabled ChargeEndThreshold 2>/dev/null; }"];
    }
    chargeLimitDetectProc.running = true;
  }

  onPercentageChanged: evaluateAutoPowerSaver()

  onPeripheralDevicesChanged: {
    const devs = root.peripheralDevices;
    const activeLow = {};
    let changed = false;
    const next = Object.assign({}, root.notifiedPeripheralKeys);
    for (let i = 0; i < devs.length; i++) {
      const d = devs[i];
      const key = d.name.toLowerCase();
      if (d.isLow && !d.charging) {
        activeLow[key] = true;
        if (Config.lowBatteryNotification && !next[key]) {
          next[key] = true;
          changed = true;
          sendPeripheralLowNotification(d.name, d.percentage);
        }
      }
    }
    const keys = Object.keys(next);
    for (let i = 0; i < keys.length; i++) {
      if (!activeLow[keys[i]]) {
        delete next[keys[i]];
        changed = true;
      }
    }
    if (changed)
      root.notifiedPeripheralKeys = next;
  }

  onIsLowChanged: {
    if (isLow) {
      if (Config.lowBatteryNotification && !lowNotified) {
        lowNotified = true;
        sendLowBatteryNotification();
      }
    } else {
      lowNotified = false;
    }
  }

  onChargingChanged: {
    if (charging)
      lowNotified = false;
    evaluateAutoPowerSaver();
  }

  readonly property string statusText: {
    if (!available)
      return "Unavailable";
    if (charging)
      return "Charging";
    if (fullyCharged || !onBattery)
      return "Plugged In";
    if (discharging)
      return "On Battery";
    return "Plugged In";
  }

  readonly property int timeRemainingSeconds: {
    if (!primaryBattery)
      return 0;
    if (charging)
      return Math.max(0, Math.round(Number(primaryBattery.timeToFull) || 0));
    if (discharging)
      return Math.max(0, Math.round(Number(primaryBattery.timeToEmpty) || 0));
    return 0;
  }

  readonly property string timeRemainingText: {
    const secs = root.timeRemainingSeconds;
    if (secs <= 0)
      return "";
    const totalMins = Math.round(secs / 60);
    const hours = Math.floor(totalMins / 60);
    const mins = totalMins % 60;
    const duration = hours > 0 ? (mins > 0 ? (hours + "h " + mins + "m") : (hours + "h")) : (mins + "m");
    return root.charging ? (duration + " until full") : (duration + " remaining");
  }

  readonly property real powerWatts: primaryBattery ? Math.abs(Number(primaryBattery.changeRate) || 0) : 0

  readonly property string powerText: {
    if (!available)
      return "";
    if (powerWatts <= 0.05)
      return "0.0 W";
    const prefix = root.discharging ? "-" : (root.charging ? "+" : "");
    return prefix + powerWatts.toFixed(1) + " W";
  }

  readonly property real capacityWh: {
    const list = root.physicalBatteries;
    if (list.length === 0)
      return root.primaryBattery ? Math.max(0, Number(root.primaryBattery.energyCapacity) || 0) : 0;
    let total = 0;
    for (let i = 0; i < list.length; i++)
      total += Math.max(0, Number(list[i].energyCapacity) || 0);
    return total;
  }

  readonly property string capacityText: capacityWh > 0 ? (capacityWh.toFixed(1) + " Wh") : ""
  property int sysfsHealthPercentage: 0
  property int cycleCount: 0
  property real temperatureC: 0
  readonly property string cycleCountText: cycleCount > 0 ? String(cycleCount) : ""
  readonly property string temperatureText: temperatureC > 0 ? (temperatureC.toFixed(1) + " °C") : ""

  readonly property int upowerHealthPercentage: {
    const list = root.physicalBatteries.length > 0 ? root.physicalBatteries : (root.primaryBattery ? [root.primaryBattery] : []);
    let weightedSum = 0;
    let totalWeight = 0;
    let simpleSum = 0;
    let count = 0;
    for (let i = 0; i < list.length; i++) {
      const dev = list[i];
      if (!dev || !dev.healthSupported || !(Number(dev.healthPercentage) > 0))
        continue;
      const raw = Number(dev.healthPercentage);
      const pct = Math.max(0, Math.min(100, raw <= 1.0 ? raw * 100.0 : raw));
      const w = Math.max(0, Number(dev.energyCapacity) || 0);
      if (w > 0) {
        weightedSum += pct * w;
        totalWeight += w;
      }
      simpleSum += pct;
      count++;
    }
    if (totalWeight > 0)
      return Math.round(weightedSum / totalWeight);
    if (count > 0)
      return Math.round(simpleSum / count);
    return 0;
  }

  readonly property int healthPercentage: upowerHealthPercentage > 0 ? upowerHealthPercentage : sysfsHealthPercentage
  readonly property bool healthAvailable: healthPercentage > 0
  readonly property int powerProfile: PowerProfiles.profile
  readonly property bool hasPerformanceProfile: Boolean(PowerProfiles.hasPerformanceProfile)

  readonly property var powerProfileOptions: {
    const list = [
      {
        value: PowerProfile.PowerSaver,
        label: "Power Saver",
        icon: "eco"
      },
      {
        value: PowerProfile.Balanced,
        label: "Balanced",
        icon: "balance"
      }
    ];
    if (root.hasPerformanceProfile) {
      list.push({
        value: PowerProfile.Performance,
        label: "Performance",
        icon: "bolt"
      });
    }
    return list;
  }

  readonly property string iconName: {
    if (!available) {
      return "battery_unknown";
    }
    if (charging) {
      return "battery_charging_full";
    }
    if (fullyCharged || !onBattery) {
      return "power";
    }
    if (percentage >= 90) {
      return "battery_full";
    }
    if (percentage >= 60) {
      return "battery_5_bar";
    }
    if (percentage >= 35) {
      return "battery_3_bar";
    }
    if (percentage >= 15) {
      return "battery_2_bar";
    }
    return "battery_alert";
  }

  function peripheralIconFor(dev): string {
    if (!dev)
      return "devices_other";
    const t = dev.type;
    if (t === UPowerDeviceType.Mouse)
      return "mouse";
    if (t === UPowerDeviceType.Keyboard)
      return "keyboard";
    if (t === UPowerDeviceType.Headset)
      return "headset_mic";
    if (t === UPowerDeviceType.Headphones)
      return "headphones";
    if (t === UPowerDeviceType.GamingInput)
      return "sports_esports";
    if (t === UPowerDeviceType.Phone)
      return "smartphone";
    if (t === UPowerDeviceType.Tablet)
      return "tablet";
    if (t === UPowerDeviceType.Monitor)
      return "monitor";
    const label = ((dev.model || "") + " " + (dev.nativePath || "")).toLowerCase();
    if (label.includes("mouse"))
      return "mouse";
    if (label.includes("keyboard"))
      return "keyboard";
    if (label.includes("headset") || label.includes("headphone") || label.includes("bud") || label.includes("pod"))
      return "headphones";
    return "devices_other";
  }

  function sendPeripheralLowNotification(name: string, pct: int): void {
    if (peripheralNotifyProc.running)
      return;
    peripheralNotifyProc.command = ["notify-send", "-u", "critical", "-a", "Wisp Shell", "-i", "battery-caution-symbolic", name + " Low Battery", pct + "% remaining."];
    peripheralNotifyProc.running = true;
  }

  function sendLowBatteryNotification(): void {
    if (lowBatteryNotifyProc.running)
      return;
    lowBatteryNotifyProc.command = ["notify-send", "-u", "critical", "-a", "Wisp Shell", "-i", "battery-caution-symbolic", "Low Battery", root.percentage + "% remaining. Connect a charger soon."];
    lowBatteryNotifyProc.running = true;
  }

  function refreshBatteryInfo(): void {
    if (!healthProc.running)
      healthProc.running = true;
    refreshChargeLimit();
  }

  function open(): void {
    anchorRect = Qt.rect(0, 0, 0, 0);
    isOpen = true;
    refreshBatteryInfo();
  }

  function close(): void {
    isOpen = false;
  }

  function toggle(): void {
    isOpen ? close() : open();
  }

  function toggleFromWidget(rect): void {
    if (isOpen) {
      close();
    } else {
      anchorRect = rect;
      isOpen = true;
      refreshBatteryInfo();
    }
  }

  function setPowerProfile(profile: int): void {
    PowerProfiles.profile = profile;
  }

  Process {
    id: peripheralNotifyProc
    running: false
  }

  Process {
    id: lowBatteryNotifyProc
    running: false
  }

  Process {
    id: chargeLimitDetectProc
    running: true
    command: ["sh", "-c", "path=$(busctl --no-pager call org.freedesktop.UPower /org/freedesktop/UPower org.freedesktop.UPower EnumerateDevices 2>/dev/null | grep -oE '/org/freedesktop/UPower/devices/battery_[^\" ]+' | head -n1); [ -n \"$path\" ] && { printf 'PATH=%s\\n' \"$path\"; busctl --no-pager get-property org.freedesktop.UPower \"$path\" org.freedesktop.UPower.Device ChargeThresholdSupported ChargeThresholdEnabled ChargeEndThreshold 2>/dev/null; }"]
    stdout: StdioCollector {
      onStreamFinished: {
        const out = text.split("\n").map(line => line.trim()).filter(line => line.length > 0);
        if (out.length === 0)
          return;
        if (out[0].startsWith("PATH="))
          root.upowerBatteryPath = out[0].slice(5);
        if (out.length >= 4) {
          root.chargeLimitSupported = out[1] === "b true";
          if (!chargeLimitSetProc.running && root.queuedChargeLimitEnabled === null)
            root.chargeLimitEnabled = out[2] === "b true";
          const endVal = parseInt(out[3].replace(/^u\s+/, ""), 10);
          if (!Number.isNaN(endVal) && endVal > 0)
            root.chargeLimitEnd = endVal;
        }
      }
    }
  }

  Process {
    id: chargeLimitSetProc
    property bool previousEnabled: false
    property bool pendingEnabled: false
    running: false
    onExited: exitCode => {
      const queued = root.queuedChargeLimitEnabled;
      root.queuedChargeLimitEnabled = null;
      if (queued !== null && queued !== chargeLimitSetProc.pendingEnabled) {
        chargeLimitSetProc.previousEnabled = exitCode === 0 ? chargeLimitSetProc.pendingEnabled : chargeLimitSetProc.previousEnabled;
        chargeLimitSetProc.pendingEnabled = queued;
        root.chargeLimitEnabled = queued;
        chargeLimitSetProc.command = ["busctl", "call", "org.freedesktop.UPower", root.upowerBatteryPath, "org.freedesktop.UPower.Device", "EnableChargeThreshold", "b", queued ? "true" : "false"];
        chargeLimitSetProc.running = true;
        return;
      }
      if (exitCode === 0) {
        root.chargeLimitEnabled = chargeLimitSetProc.pendingEnabled;
        root.chargeLimitError = "";
      } else {
        root.chargeLimitEnabled = chargeLimitSetProc.previousEnabled;
        root.chargeLimitError = "Failed to update charge limit";
      }
    }
  }

  Process {
    id: healthProc
    running: true
    command: ["sh", "-c", "ef=0; ed=0; cf=0; cd=0; mc=0; mt=0; for d in /sys/class/power_supply/BAT*; do [ -d \"$d\" ] || continue; if [ -r \"$d/energy_full\" ] && [ -r \"$d/energy_full_design\" ]; then f=$(cat \"$d/energy_full\"); df=$(cat \"$d/energy_full_design\"); [ \"$df\" -gt 0 ] 2>/dev/null && ef=$((ef + f)) && ed=$((ed + df)); elif [ -r \"$d/charge_full\" ] && [ -r \"$d/charge_full_design\" ]; then f=$(cat \"$d/charge_full\"); df=$(cat \"$d/charge_full_design\"); [ \"$df\" -gt 0 ] 2>/dev/null && cf=$((cf + f)) && cd=$((cd + df)); fi; if [ -r \"$d/cycle_count\" ]; then c=$(cat \"$d/cycle_count\"); [ \"$c\" -gt \"$mc\" ] 2>/dev/null && mc=$c; fi; if [ -r \"$d/temp\" ]; then t=$(cat \"$d/temp\"); [ \"$t\" -gt \"$mt\" ] 2>/dev/null && mt=$t; fi; done; h=0; if [ \"$ed\" -gt 0 ] 2>/dev/null; then h=$(awk -v f=\"$ef\" -v df=\"$ed\" 'BEGIN { printf \"%d\", (f * 100 / df) + 0.5 }'); elif [ \"$cd\" -gt 0 ] 2>/dev/null; then h=$(awk -v f=\"$cf\" -v df=\"$cd\" 'BEGIN { printf \"%d\", (f * 100 / df) + 0.5 }'); fi; printf \"%s %s %s\\n\" \"$h\" \"$mc\" \"$mt\""]

    stdout: StdioCollector {
      onStreamFinished: {
        const parts = text.trim().split(/\s+/);
        if (parts.length < 3)
          return;
        const h = parseInt(parts[0], 10);
        if (!Number.isNaN(h) && h > 0)
          root.sysfsHealthPercentage = Math.max(0, Math.min(100, h));
        const c = parseInt(parts[1], 10);
        if (!Number.isNaN(c) && c >= 0)
          root.cycleCount = c;
        const t = parseInt(parts[2], 10);
        if (!Number.isNaN(t) && t > 0)
          root.temperatureC = t / 10.0;
      }
    }
  }

  IpcHandler {
    target: "battery"

    function open(): void {
      root.open();
    }

    function close(): void {
      root.close();
    }

    function toggle(): void {
      root.toggle();
    }
  }
}
