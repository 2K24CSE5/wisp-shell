pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.UPower

Singleton {
  id: root

  readonly property var dispDev: UPower.displayDevice

  readonly property var primaryBattery: {
    if (dispDev && dispDev.isLaptopBattery && dispDev.isPresent) {
      return dispDev;
    }
    const devs = UPower.devices ? UPower.devices.values : [];
    for (let i = 0; i < devs.length; ++i) {
      const d = devs[i];
      if (d && d.isLaptopBattery && d.isPresent) {
        return d;
      }
    }
    return null;
  }

  readonly property bool available: primaryBattery !== null
  readonly property real rawPercentage: primaryBattery ? Number(primaryBattery.percentage) : 0
  readonly property int deviceState: primaryBattery ? Number(primaryBattery.state) : UPowerDeviceState.Unknown
  readonly property bool charging: available && deviceState === UPowerDeviceState.Charging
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
}
