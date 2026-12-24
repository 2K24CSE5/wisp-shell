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

    // 2. Deduplicate dual-mode (Classic + BLE) entries sharing the same name
    const all = Object.values(byAddr).concat(unnamed);
    const byName = {};
    const list = [];

    for (let i = 0; i < all.length; i++) {
      const dev = all[i];
      const key = (dev.name || dev.deviceName || "").trim().toLowerCase();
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
      const nameA = (a.name || a.deviceName || "").toLowerCase();
      const nameB = (b.name || b.deviceName || "").toLowerCase();
      return nameA.localeCompare(nameB);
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

  function isConnecting(dev): bool {
    if (!dev || !deviceActionProc.running || !pendingConnectAction)
      return false;
    const addr = (dev.address || "").toLowerCase();
    const targetAddr = connectingAddress.toLowerCase();
    if (addr.length > 0 && targetAddr.length > 0 && addr === targetAddr)
      return true;
    const name = (dev.name || dev.deviceName || "").trim().toLowerCase();
    return name.length > 0 && connectingName.length > 0 && name === connectingName;
  }

  function deviceStatusText(dev): string {
    if (!dev)
      return "";
    if (isConnecting(dev))
      return "Connecting...";
    if (dev.connected)
      return "Connected";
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
    try {
      adapter.discovering = !adapter.discovering;
    } catch (e) {}
  }

  function startScan(): void {
    if (!available || !powered || scanning)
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
      try {
        dev.connected = true;
      } catch (e) {}
      if (dev.address)
        cmds.push("bluetoothctl connect " + dev.address);
    } else {
      if (connectingAddress === dev.address || (targetName.length > 0 && connectingName === targetName)) {
        connectingAddress = "";
        connectingName = "";
        pendingConnectAction = false;
      }
      for (let i = 0; i < matching.length; i++) {
        try {
          matching[i].connected = false;
        } catch (e) {}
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

  Process {
    id: powerToggleProc
    running: false
  }

  Process {
    id: deviceActionProc
    running: false

    onExited: {
      root.connectingAddress = "";
      root.connectingName = "";
      root.pendingConnectAction = false;
    }
  }
}
