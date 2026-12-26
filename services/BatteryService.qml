pragma Singleton
pragma ComponentBehavior: Bound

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

  readonly property var physicalBattery: {
    const devs = UPower.devices ? UPower.devices.values : [];
    for (let i = 0; i < devs.length; ++i) {
      const d = devs[i];
      if (d && d.isLaptopBattery && d.isPresent)
        return d;
    }
    return null;
  }

  readonly property var primaryBattery: {
    if (dispDev && dispDev.isLaptopBattery && dispDev.isPresent)
      return dispDev;
    return physicalBattery;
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
  }

  function sendLowBatteryNotification(): void {
    if (lowBatteryNotifyProc.running)
      return;
    lowBatteryNotifyProc.command = ["notify-send", "-u", "critical", "-a", "Wisp Shell", "-i", "battery-caution-symbolic", "Low Battery", root.percentage + "% remaining. Connect a charger soon."];
    lowBatteryNotifyProc.running = true;
  }

  Process {
    id: lowBatteryNotifyProc
    running: false
  }

  readonly property string statusText: {
    if (!available)
      return "Unavailable";
    if (fullyCharged)
      return "Fully Charged";
    if (charging)
      return "Charging";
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
    if (powerWatts <= 0.05)
      return "";
    const prefix = root.discharging ? "-" : (root.charging ? "+" : "");
    return prefix + powerWatts.toFixed(1) + " W";
  }

  readonly property real capacityWh: {
    const dev = root.physicalBattery || root.primaryBattery;
    return dev ? Math.max(0, Number(dev.energyCapacity) || 0) : 0;
  }
  readonly property string capacityText: capacityWh > 0 ? (capacityWh.toFixed(1) + " Wh") : ""

  property int sysfsHealthPercentage: 0

  readonly property int upowerHealthPercentage: {
    const dev = root.physicalBattery || root.primaryBattery;
    if (dev && dev.healthSupported && Number(dev.healthPercentage) > 0) {
      const raw = Number(dev.healthPercentage);
      return Math.max(0, Math.min(100, Math.round(raw <= 1.0 ? raw * 100.0 : raw)));
    }
    return 0;
  }

  readonly property int healthPercentage: upowerHealthPercentage > 0 ? upowerHealthPercentage : sysfsHealthPercentage
  readonly property bool healthAvailable: healthPercentage > 0

  Process {
    id: healthProc
    running: true
    command: ["sh", "-c", "for d in /sys/class/power_supply/BAT*; do [ -d \"$d\" ] || continue; if [ -r \"$d/energy_full\" ] && [ -r \"$d/energy_full_design\" ]; then f=$(cat \"$d/energy_full\"); df=$(cat \"$d/energy_full_design\"); elif [ -r \"$d/charge_full\" ] && [ -r \"$d/charge_full_design\" ]; then f=$(cat \"$d/charge_full\"); df=$(cat \"$d/charge_full_design\"); else continue; fi; if [ \"$df\" -gt 0 ] 2>/dev/null; then awk -v f=\"$f\" -v df=\"$df\" 'BEGIN { printf \"%d\\n\", (f * 100 / df) + 0.5 }'; exit 0; fi; done"]

    stdout: SplitParser {
      onRead: data => {
        const val = parseInt(data.trim(), 10);
        if (!Number.isNaN(val) && val > 0)
          root.sysfsHealthPercentage = Math.max(0, Math.min(100, val));
      }
    }
  }

  readonly property int powerProfile: PowerProfiles.profile
  readonly property bool hasPerformanceProfile: Boolean(PowerProfiles.hasPerformanceProfile)

  readonly property string iconName: {
    if (!available) {
      return "battery_unknown";
    }
    if (charging) {
      return "battery_charging_full";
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

  function open(): void {
    anchorRect = Qt.rect(0, 0, 0, 0);
    isOpen = true;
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
    }
  }

  Connections {
    target: NiriService
    function onOverviewOpenChanged() {
      if (!NiriService.overviewOpen && root.isOpen)
        root.close();
    }
  }

  function setPowerProfile(profile: int): void {
    PowerProfiles.profile = profile;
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
