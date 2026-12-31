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
  property string errorAddress: ""
  property string connectError: ""
  property string detailsTargetAddress: ""
  property string adapterAlias: ""
  property string aliasError: ""
  property string deviceAliasError: ""
  property string deviceRssi: ""
  property bool discoverable: false
  property bool hideUnnamedDevices: true
  property string pairingPromptType: ""
  property string pairingAddress: ""
  property string pairingPasskey: ""
  property string audioCardName: ""
  property string activeAudioProfile: ""
  property var audioProfiles: []
  property bool wasPowered: false

  onPoweredChanged: {
    if (powered && !wasPowered) {
      refreshAdapterAlias();
    } else if (!powered) {
      autoReconnectTimer.stop();
      clearConnectError();
      cancelPairing();
      clearAudioProfiles();
      clearDeviceInfo();
      aliasError = "";
      deviceAliasError = "";
    }
    wasPowered = powered;
  }

  readonly property var macRegex: /^([0-9A-Fa-f]{2}[:-]){5}[0-9A-Fa-f]{2}$/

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

    const deduped = [];
    const seen = Object.values(byName);
    const pushIfVisible = dev => {
      if (!root.hideUnnamedDevices || dev.connected || dev.paired || !root.isUnnamedDevice(dev))
        deduped.push(dev);
    };
    for (let i = 0; i < list.length; i++)
      pushIfVisible(list[i]);
    for (let i = 0; i < seen.length; i++)
      pushIfVisible(seen[i]);

    deduped.sort((a, b) => {
      const ac = Boolean(a.connected);
      const bc = Boolean(b.connected);
      if (ac !== bc)
        return ac ? -1 : 1;
      const ap = Boolean(a.paired);
      const bp = Boolean(b.paired);
      if (ap !== bp)
        return ap ? -1 : 1;
      return deviceLabel(a).toLowerCase().localeCompare(deviceLabel(b).toLowerCase());
    });
    return deduped;
  }

  readonly property var deviceBuckets: {
    const connectedList = [];
    const pairedList = [];
    const availableList = [];
    const list = devices;
    for (let i = 0; i < list.length; i++) {
      const dev = list[i];
      if (dev.connected)
        connectedList.push(dev);
      if (dev.paired)
        pairedList.push(dev);
      else
        availableList.push(dev);
    }
    return {
      connected: connectedList,
      paired: pairedList,
      available: availableList
    };
  }

  readonly property var connectedDevices: deviceBuckets.connected
  readonly property var pairedDevices: deviceBuckets.paired
  readonly property var availableDevices: deviceBuckets.available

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

  function deviceLabel(dev): string {
    return dev ? (dev.name || dev.deviceName || "") : "";
  }

  function isUnnamedDevice(dev): bool {
    const label = deviceLabel(dev).trim();
    if (label.length === 0)
      return true;
    return macRegex.test(label);
  }

  function clearDeviceInfo(): void {
    deviceRssi = "";
  }

  function refreshDeviceInfo(addr): void {
    clearDeviceInfo();
    if (!addr || deviceInfoProc.running)
      return;
    deviceInfoProc.collected = "";
    deviceInfoProc.command = ["bluetoothctl", "info", addr];
    deviceInfoProc.running = true;
  }

  function clearAudioProfiles(): void {
    audioCardName = "";
    activeAudioProfile = "";
    audioProfiles = [];
  }

  function refreshAudioProfiles(addr): void {
    clearAudioProfiles();
    if (!addr)
      return;
    const cardSuffix = addr.trim().toUpperCase().replace(/:/g, "_");
    audioCardProc.targetCard = "bluez_card." + cardSuffix;
    audioCardProc.collected = "";
    audioCardProc.command = ["pactl", "list", "cards"];
    audioCardProc.running = true;
  }

  function formatAudioProfile(name, desc): string {
    const n = (name || "").toLowerCase();
    if (n.indexOf("a2dp-sink") !== -1)
      return "A2DP";
    if (n.indexOf("headset-head-unit") !== -1 || n.indexOf("handsfree") !== -1)
      return "HFP/HSP";
    if (n === "off")
      return "Off";
    return desc || name;
  }

  function setAudioProfile(profileName): void {
    if (!audioCardName || !profileName || audioSetProc.running)
      return;
    activeAudioProfile = profileName;
    audioSetProc.command = ["pactl", "set-card-profile", audioCardName, profileName];
    audioSetProc.running = true;
  }

  function clearPairingPrompt(): void {
    pairingPromptType = "";
    pairingPasskey = "";
    pairingAddress = "";
  }

  function respondPairingConfirm(accepted): void {
    if (!pairAgentProc.running) {
      clearPairingPrompt();
      return;
    }
    pairAgentProc.write(accepted ? "yes\n" : "no\n");
    if (accepted)
      connectTimeoutTimer.restart();
    else
      cancelConnecting();
    clearPairingPrompt();
  }

  function respondPairingPin(pin): void {
    if (!pairAgentProc.running) {
      clearPairingPrompt();
      return;
    }
    const trimmed = (pin || "").trim();
    pairAgentProc.write(trimmed + "\n");
    connectTimeoutTimer.restart();
    clearPairingPrompt();
  }

  function cancelPairing(): void {
    if (pairAgentProc.running) {
      pairAgentProc.write("quit\n");
      pairAgentProc.running = false;
    }
    clearPairingPrompt();
  }

  function findDevice(addr): var {
    if (!addr)
      return null;
    const target = addr.toLowerCase();
    for (let i = 0; i < devices.length; i++) {
      const dev = devices[i];
      if (dev && (dev.address || "").toLowerCase() === target)
        return dev;
    }
    for (let i = 0; i < rawDevices.length; i++) {
      const dev = rawDevices[i];
      if (dev && (dev.address || "").toLowerCase() === target)
        return dev;
    }
    return null;
  }

  function clearConnectError(): void {
    errorAddress = "";
    connectError = "";
  }

  function hasError(dev): bool {
    if (!dev || connectError.length === 0 || errorAddress.length === 0 || dev.connected)
      return false;
    return (dev.address || "").toLowerCase() === errorAddress.toLowerCase();
  }

  function isConnecting(dev): bool {
    if (!dev || !pendingConnectAction)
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
    if (hasError(dev))
      return connectError;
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

  function deviceTypeLabel(dev): string {
    const icon = deviceIcon(dev);
    if (icon === "headphones")
      return "Headphones";
    if (icon === "speaker")
      return "Speaker";
    if (icon === "keyboard")
      return "Keyboard";
    if (icon === "mouse")
      return "Mouse";
    if (icon === "smartphone")
      return "Phone";
    return "Bluetooth Device";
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
    if (nextPowered)
      autoReconnectTimer.restart();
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

  function refreshAdapterAlias(): void {
    if (!available || aliasProc.running)
      return;
    aliasProc.collected = "";
    aliasProc.command = ["bluetoothctl", "show"];
    aliasProc.running = true;
  }

  function setAdapterAlias(name): void {
    const trimmed = (name || "").trim();
    if (!available || trimmed.length === 0)
      return;
    aliasError = "";
    aliasSetProc.pendingAlias = trimmed;
    aliasSetProc.command = ["bluetoothctl", "system-alias", trimmed];
    aliasSetProc.running = true;
  }

  function toggleDiscoverable(): void {
    if (!available || !powered || discoverableProc.running)
      return;
    const nextVal = !root.discoverable;
    root.discoverable = nextVal;
    try {
      adapter.discoverable = nextVal;
    } catch (e) {}
    discoverableProc.command = ["bluetoothctl", "discoverable", nextVal ? "on" : "off"];
    discoverableProc.running = true;
  }

  function setDeviceAlias(dev, name): void {
    const trimmed = (name || "").trim();
    if (!dev || !dev.address || !available || trimmed.length === 0)
      return;
    deviceAliasError = "";
    const devSuffix = dev.address.trim().toUpperCase().replace(/:/g, "_");
    const objPath = "/org/bluez/hci0/dev_" + devSuffix;
    deviceAliasProc.command = ["busctl", "set-property", "org.bluez", objPath, "org.bluez.Device1", "Alias", "s", trimmed];
    deviceAliasProc.running = true;
  }

  function setDeviceTrusted(dev, trusted): void {
    if (!dev || !dev.address || !available)
      return;
    try {
      dev.trusted = Boolean(trusted);
    } catch (e) {}
    trustProc.command = ["bluetoothctl", trusted ? "trust" : "untrust", dev.address];
    trustProc.running = true;
  }

  function cancelConnecting(): void {
    connectTimeoutTimer.stop();
    if (deviceActionProc.running)
      deviceActionProc.running = false;
    cancelPairing();
    connectingAddress = "";
    connectingName = "";
    pendingConnectAction = false;
  }

  function toggleDeviceConnection(dev): void {
    if (!dev || !available || !powered)
      return;
    if (isConnecting(dev)) {
      cancelConnecting();
      return;
    }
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
      clearConnectError();
      connectingAddress = dev.address || "";
      connectingName = targetName;
      pendingConnectAction = true;
      connectTimeoutTimer.restart();
      if (dev.address && !dev.paired) {
        pairAgentProc.targetAddress = dev.address;
        if (pairAgentProc.running)
          pairAgentProc.running = false;
        pairAgentProc.running = true;
        return;
      }
      if (dev.address) {
        cmds.push("bluetoothctl trust " + dev.address);
        cmds.push("bluetoothctl connect " + dev.address);
      }
    } else {
      if (hasError(dev))
        clearConnectError();
      if (connectingAddress === dev.address || (targetName.length > 0 && connectingName === targetName))
        cancelConnecting();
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
    if (hasError(dev))
      clearConnectError();
    if (isConnecting(dev))
      cancelConnecting();
    if (deviceActionProc.running)
      deviceActionProc.running = false;
    deviceActionProc.command = ["bluetoothctl", "remove", dev.address];
    deviceActionProc.running = true;
  }

  Process {
    id: powerToggleProc
    running: false
  }

  Process {
    id: trustProc
    running: false
  }

  Process {
    id: deviceAliasProc
    running: false
    onExited: exitCode => {
      if (exitCode !== 0)
        root.deviceAliasError = "Failed to rename device";
      else
        root.deviceAliasError = "";
    }
  }

  Process {
    id: aliasSetProc
    property string pendingAlias: ""
    running: false
    onExited: exitCode => {
      if (exitCode === 0) {
        root.adapterAlias = aliasSetProc.pendingAlias;
        root.aliasError = "";
      } else {
        root.aliasError = "Failed to change device name";
      }
      aliasSetProc.pendingAlias = "";
    }
  }

  Process {
    id: deviceInfoProc
    property string collected: ""
    running: false
    stdout: SplitParser {
      onRead: data => {
        deviceInfoProc.collected += data + "\n";
      }
    }
    onExited: {
      const match = deviceInfoProc.collected.match(/RSSI:\s*(?:0x[0-9a-fA-F]+\s*\()?(-?\d+)\)?/i);
      root.deviceRssi = match ? (match[1] + " dBm") : "";
    }
  }

  Process {
    id: discoverableProc
    running: false
  }

  Process {
    id: audioSetProc
    running: false
  }

  Process {
    id: audioCardProc
    property string targetCard: ""
    property string collected: ""
    running: false
    stdout: SplitParser {
      onRead: data => {
        audioCardProc.collected += data + "\n";
      }
    }
    onExited: {
      const blocks = audioCardProc.collected.split(/\nCard #\d+/);
      for (let i = 0; i < blocks.length; i++) {
        const block = blocks[i];
        if (block.indexOf("Name: " + audioCardProc.targetCard) === -1)
          continue;
        const lines = block.split("\n");
        let inProfiles = false;
        let active = "";
        const bestByLabel = {};
        const order = [];
        for (let j = 0; j < lines.length; j++) {
          const trimmed = lines[j].trim();
          if (trimmed === "Profiles:") {
            inProfiles = true;
            continue;
          }
          if (trimmed.startsWith("Active Profile:")) {
            inProfiles = false;
            active = trimmed.substring(15).trim();
            continue;
          }
          if (inProfiles) {
            if (trimmed.startsWith("Ports:")) {
              inProfiles = false;
              continue;
            }
            if (trimmed.indexOf("available: no") !== -1)
              continue;
            const match = trimmed.match(/^([A-Za-z0-9_.:-]+):\s+(.+?)(?:\s+\(|$)/);
            if (match) {
              const pName = match[1];
              const pDesc = match[2];
              const prioMatch = trimmed.match(/priority:\s*(\d+)/);
              const prio = prioMatch ? parseInt(prioMatch[1], 10) : 0;
              const label = root.formatAudioProfile(pName, pDesc);
              const existing = bestByLabel[label];
              if (!existing) {
                bestByLabel[label] = { name: pName, label: label, prio: prio };
                order.push(label);
              } else if (pName === active || (existing.name !== active && prio > existing.prio)) {
                bestByLabel[label] = { name: pName, label: label, prio: prio };
              }
            }
          }
        }
        const found = [];
        for (let k = 0; k < order.length; k++)
          found.push({ name: bestByLabel[order[k]].name, label: bestByLabel[order[k]].label });
        root.audioCardName = audioCardProc.targetCard;
        root.activeAudioProfile = active;
        root.audioProfiles = found;
        return;
      }
    }
  }

  Process {
    id: pairAgentProc
    property string targetAddress: ""
    running: false
    stdinEnabled: true
    command: ["bluetoothctl"]
    onStarted: {
      write("agent KeyboardDisplay\n");
      write("default-agent\n");
      write("pairable on\n");
      write("pair " + targetAddress + "\n");
    }
    stdout: SplitParser {
      onRead: data => {
        const line = data.trim();
        const passkeyMatch = line.match(/Confirm passkey\s+(\d+)/i);
        if (passkeyMatch) {
          root.pairingAddress = pairAgentProc.targetAddress;
          root.pairingPasskey = passkeyMatch[1];
          root.pairingPromptType = "confirm";
          connectTimeoutTimer.stop();
          return;
        }
        if (/Enter PIN code|Enter passkey/i.test(line)) {
          root.pairingAddress = pairAgentProc.targetAddress;
          root.pairingPasskey = "";
          root.pairingPromptType = "pin";
          connectTimeoutTimer.stop();
          return;
        }
        if (/Authorize service|Request authorization/i.test(line)) {
          pairAgentProc.write("yes\n");
          return;
        }
        if (/Pairing successful/i.test(line)) {
          root.clearPairingPrompt();
          pairAgentProc.write("trust " + pairAgentProc.targetAddress + "\n");
          pairAgentProc.write("connect " + pairAgentProc.targetAddress + "\n");
          pairAgentProc.write("quit\n");
          return;
        }
        if (/Failed to pair|Authentication Failed|Authentication Canceled|not available/i.test(line)) {
          root.clearPairingPrompt();
          root.errorAddress = pairAgentProc.targetAddress;
          root.connectError = "Pairing failed";
          pairAgentProc.write("quit\n");
        }
      }
    }
    onExited: {
      connectTimeoutTimer.stop();
      root.clearPairingPrompt();
      root.connectingAddress = "";
      root.connectingName = "";
      root.pendingConnectAction = false;
    }
  }

  Process {
    id: aliasProc
    property string collected: ""
    running: false
    stdout: SplitParser {
      onRead: data => {
        aliasProc.collected += data + "\n";
      }
    }
    onExited: {
      const lines = aliasProc.collected.split("\n");
      let foundAlias = "";
      let foundName = "";
      for (let i = 0; i < lines.length; i++) {
        const line = lines[i].trim();
        if (line.startsWith("Alias:"))
          foundAlias = line.substring(6).trim();
        else if (line.startsWith("Name:"))
          foundName = line.substring(5).trim();
        else if (line.startsWith("Discoverable:"))
          root.discoverable = line.substring(13).trim().toLowerCase() === "yes";
      }
      if (foundAlias.length > 0)
        root.adapterAlias = foundAlias;
      else if (foundName.length > 0)
        root.adapterAlias = foundName;
    }
  }

  Process {
    id: deviceActionProc
    running: false

    onExited: exitCode => {
      connectTimeoutTimer.stop();
      if (root.pendingConnectAction && exitCode !== 0 && root.connectingAddress.length > 0) {
        root.errorAddress = root.connectingAddress;
        root.connectError = "Failed to connect";
      }
      root.connectingAddress = "";
      root.connectingName = "";
      root.pendingConnectAction = false;
    }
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
      if (root.pendingConnectAction && root.connectingAddress.length > 0) {
        root.errorAddress = root.connectingAddress;
        root.connectError = "Connection timed out";
      }
      if (deviceActionProc.running)
        deviceActionProc.running = false;
      root.cancelPairing();
      root.connectingAddress = "";
      root.connectingName = "";
      root.pendingConnectAction = false;
    }
  }
}
