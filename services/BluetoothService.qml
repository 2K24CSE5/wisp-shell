pragma Singleton
import Quickshell
import Quickshell.Bluetooth
import QtQuick

Singleton {
  id: root

  readonly property var adapter: Bluetooth.defaultAdapter
  readonly property bool available: adapter !== null && adapter !== undefined
  readonly property bool powered: available ? Boolean(adapter.enabled) : false

  readonly property var devices: {
    if (!available || !adapter.devices)
      return [];
    const list = [];
    for (let i = 0; i < adapter.devices.length; i++) {
      const dev = adapter.devices[i];
      if (dev)
        list.push(dev);
    }
    return list;
  }

  readonly property var connectedDevices: {
    const out = [];
    for (let i = 0; i < devices.length; i++) {
      if (devices[i].connected)
        out.push(devices[i]);
    }
    return out;
  }

  readonly property bool connected: powered && connectedDevices.length > 0
  readonly property string connectedDeviceName: connectedDevices.length > 0 ? (connectedDevices[0].name || connectedDevices[0].deviceName || "") : ""

  readonly property string iconName: {
    if (!available)
      return "";
    if (!powered)
      return "bluetooth_disabled";
    if (connected)
      return "bluetooth_connected";
    return "bluetooth";
  }

  function togglePower(): void {
    if (available) {
      adapter.enabled = !adapter.enabled;
    }
  }
}
