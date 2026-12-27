pragma Singleton
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io
import QtQuick

Singleton {
  id: root

  readonly property var adapter: Bluetooth.defaultAdapter
  readonly property bool available: adapter !== null && adapter !== undefined
  readonly property bool powered: available ? Boolean(adapter.enabled) : false
  readonly property bool scanning: available ? Boolean(adapter.discovering) : false

  property string connectingAddress: ""
  property string connectingName: ""
  property bool pendingConnectAction: false
  property bool wasPowered: false

  onPoweredChanged: {
    if (powered && !wasPowered)
      autoReconnectTimer.restart();
    else if (!powered)
      autoReconnectTimer.stop();
    wasPowered = powered;
  }

  readonly property var rawDevices: {
    if (!available || !adapter.devices)
      return [];
    const source = adapter.devices.values !== undefined ? adapter.devices.values : adapter.devices;
    const out = [];
    for (let i = 0; i < source.length; i++) {
      if (source[i])
        out.push(source[i]);
    }
    return out;
  }

  function deviceLabel(dev): string {
    return dev ? (dev.name || dev.deviceName || "") : "";
  }

  readonly property var devices: {
    const byAddr = {};
    const unnamed = [];
    for (let i = 0; i < rawDevices.length; i++) {
      const dev = rawDevices[i];
      if (dev.address)
        byAddr[dev.address] = dev;
      else
        unnamed.push(dev);
    }

    const all = Object.values(byAddr).concat(unnamed);
    const byName = {};
    const list = [];

    for (let i = 0; i < all.length; i++) {
      const dev = all[i];
      const key = deviceLabel(dev).trim().toLowerCase();
      if (!key) {
        list.push(dev);
        continue;
      }

      const existing = byName[key];
      if (!existing) {
        byName[key] = dev;
        continue;
      }

      const existingIcon = root.deviceIcon(existing);
      const currentIcon = root.deviceIcon(dev);
      const existingGeneric = (existingIcon === "bluetooth" || existingIcon === "bluetooth_connected");
      const currentGeneric = (currentIcon === "bluetooth" || currentIcon === "bluetooth_connected");

      if (existingGeneric && !currentGeneric) {
        byName[key] = dev;
      } else if (existingGeneric === currentGeneric) {
        if (dev.connected && !existing.connected)
          byName[key] = dev;
        else if (dev.paired && !existing.paired)
          byName[key] = dev;
      }
    }

    const deduped = list.concat(Object.values(byName));
    deduped.sort((a, b) => {
      if (Boolean(a.connected) !== Boolean(b.connected))
        return a.connected ? -1 : 1;
      if (Boolean(a.paired) !== Boolean(b.paired))
        return a.paired ? -1 : 1;
      return deviceLabel(a).toLowerCase().localeCompare(deviceLabel(b).toLowerCase());
    });
    return deduped;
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
  readonly property string connectedDeviceName: connectedDevices.length > 0 ? deviceLabel(connectedDevices[0]) : ""

  readonly property string iconName: {
    if (!available)
      return "";
    if (!powered)
      return "bluetooth_disabled";
    if (connected)
      return "bluetooth_connected";
    return "bluetooth";
  }

  function isConnecting(dev): bool {
    if (!dev || !pendingConnectAction || dev.connected)
      return false;
    const addr = (dev.address || "").toLowerCase();
    const targetAddr = connectingAddress.toLowerCase();
    if (addr.length > 0 && targetAddr.length > 0 && addr === targetAddr)
      return true;
    const name = deviceLabel(dev).trim().toLowerCase();
    return name.length > 0 && connectingName.length > 0 && name === connectingName;
  }

  function deviceStatusText(dev): string {
    if (!dev)
      return "";
    if (isConnecting(dev))
      return "Connecting...";
    if (dev.connected) {
      if (dev.batteryAvailable && typeof dev.battery === "number" && !isNaN(dev.battery)) {
        const pct = Math.max(0, Math.min(100, Math.round(dev.battery * 100)));
        return "Connected • " + pct + "%";
      }
      return "Connected";
    }
    if (dev.paired)
      return "Paired";
    return "";
  }

  function deviceIcon(dev): string {
    if (!dev)
      return "bluetooth";
    const name = ((dev.name || dev.deviceName || "") + " " + (dev.icon || "")).toLowerCase();
    if (name.indexOf("headphone") !== -1 || name.indexOf("buds") !== -1 || name.indexOf("airpods") !== -1 || name.indexOf("headset") !== -1)
      return "headphones";
    if (name.indexOf("speaker") !== -1 || name.indexOf("audio") !== -1)
      return "speaker";
    if (name.indexOf("keyboard") !== -1)
      return "keyboard";
    if (name.indexOf("mouse") !== -1)
      return "mouse";
    if (name.indexOf("phone") !== -1)
      return "smartphone";
    return dev.connected ? "bluetooth_connected" : "bluetooth";
  }

  function togglePower(): void {
    if (!available || powerToggleProc.running)
      return;
    const nextPowered = !root.powered;
    try {
      adapter.enabled = nextPowered;
    } catch (e) {}
    powerToggleProc.command = ["bluetoothctl", "power", nextPowered ? "on" : "off"];
    powerToggleProc.running = true;
  }

  function toggleScan(): void {
    if (!available || !powered)
      return;
    if (scanning)
      stopScan();
    else
      startScan();
  }

  function startScan(): void {
    if (!available || !powered)
      return;
    try {
      adapter.discovering = true;
    } catch (e) {}
  }

  function stopScan(): void {
    if (!available || !scanning)
      return;
    try {
      adapter.discovering = false;
    } catch (e) {}
  }

  function toggleDeviceConnection(dev): void {
    if (!dev || !available || !powered)
      return;
    const shouldConnect = !dev.connected;
    const targetName = (dev.name || dev.deviceName || "").trim().toLowerCase();

    const matching = [];
    for (let i = 0; i < rawDevices.length; i++) {
      const other = rawDevices[i];
      if (!other || !other.address)
        continue;
      const otherName = (other.name || other.deviceName || "").trim().toLowerCase();
      const sameDevice = (other.address === dev.address) || (targetName.length > 0 && otherName === targetName);
      if (sameDevice)
        matching.push(other);
    }

    const cmds = [];
    if (shouldConnect) {
      connectingAddress = dev.address || "";
      connectingName = targetName;
      pendingConnectAction = true;
      connectTimeoutTimer.restart();
      if (dev.address) {
        if (!dev.paired) {
          cmds.push("bluetoothctl pairable on");
          cmds.push("bluetoothctl pair " + dev.address);
        }
        cmds.push("bluetoothctl trust " + dev.address);
        cmds.push("bluetoothctl connect " + dev.address);
      }
    } else {
      if (connectingAddress === dev.address || (targetName.length > 0 && connectingName === targetName)) {
        connectTimeoutTimer.stop();
        connectingAddress = "";
        connectingName = "";
        pendingConnectAction = false;
      }
      for (let i = 0; i < matching.length; i++) {
        if (matching[i].connected || matching[i].address === dev.address)
          cmds.push("bluetoothctl disconnect " + matching[i].address);
      }
      if (cmds.length === 0 && dev.address)
        cmds.push("bluetoothctl disconnect " + dev.address);
    }

    if (cmds.length === 0)
      return;

    if (deviceActionProc.running)
      deviceActionProc.running = false;
    deviceActionProc.command = ["sh", "-c", cmds.join("; ")];
    deviceActionProc.running = true;
  }

  function removeDevice(dev): void {
    if (!dev || !dev.address || !available)
      return;
    if (deviceActionProc.running)
      deviceActionProc.running = false;
    deviceActionProc.command = ["bluetoothctl", "remove", dev.address];
    deviceActionProc.running = true;
  }

  Timer {
    id: autoReconnectTimer
    interval: 1500
    repeat: false
    onTriggered: {
      if (!root.available || !root.powered || root.connected || root.pendingConnectAction)
        return;
      for (let i = 0; i < root.devices.length; i++) {
        const dev = root.devices[i];
        if (dev && dev.paired && dev.trusted && dev.address && !dev.connected) {
          root.toggleDeviceConnection(dev);
          break;
        }
      }
    }
  }

  Timer {
    id: connectTimeoutTimer
    interval: 15000
    repeat: false
    onTriggered: {
      root.connectingAddress = "";
      root.connectingName = "";
      root.pendingConnectAction = false;
    }
  }

  Process {
    id: powerToggleProc
    running: false
  }

  Process {
    id: deviceActionProc
    running: false

    onExited: {
      connectTimeoutTimer.stop();
      root.connectingAddress = "";
      root.connectingName = "";
      root.pendingConnectAction = false;
    }
  }
}
