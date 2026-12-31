pragma ComponentBehavior: Bound
pragma Singleton
import Quickshell
import Quickshell.Io
import Quickshell.Networking
import QtQuick

Singleton {
  id: root

  readonly property var devicesModel: Networking.devices
  readonly property int devicesCount: (devicesModel && devicesModel.count !== undefined) ? devicesModel.count : 0

  readonly property var wifiDevice: {
    void root.devicesCount;
    const devs = modelItems(devicesModel);
    for (let i = 0; i < devs.length; i++) {
      const dev = devs[i];
      if (dev && dev.type === DeviceType.Wifi)
        return dev;
    }
    return null;
  }

  readonly property var wiredDevice: {
    void root.devicesCount;
    const devs = modelItems(devicesModel);
    for (let i = 0; i < devs.length; i++) {
      const dev = devs[i];
      if (dev && dev.type === DeviceType.Wired)
        return dev;
    }
    return null;
  }

  readonly property var networksModel: wifiDevice ? wifiDevice.networks : null
  readonly property int networksCount: (networksModel && networksModel.count !== undefined) ? networksModel.count : 0

  readonly property bool wifiEnabled: Networking.wifiEnabled
  readonly property bool isEthernet: Boolean(wiredDevice && wiredDevice.connected)
  readonly property bool isWifi: Boolean(wifiDevice && wifiDevice.connected)
  readonly property bool connected: isEthernet || isWifi
  readonly property bool scanning: Boolean(wifiDevice && wifiDevice.scannerEnabled)
  readonly property string activeType: isEthernet ? "ethernet" : (isWifi ? "wifi" : "none")
  readonly property string iconName: {
    if (isEthernet)
      return "settings_ethernet";
    if (isWifi)
      return "wifi";
    if (wifiEnabled)
      return "wifi_find";
    return "wifi_off";
  }

  property string ssid: ""
  property string previousSsid: ""
  property var wifiNetworks: []
  property string connectingSsid: ""
  property string connectError: ""
  property string errorSsid: ""
  property string detailsTargetSsid: ""
  property var vpnUsernames: ({})
  property bool vpnConnected: false

  function refreshVpnStatus(): void {
    if (!vpnStatusProc.running)
      vpnStatusProc.running = true;
  }
  property bool scanWanted: false
  property bool scanBurst: false

  onDevicesModelChanged: rebuildNetworks()
  onDevicesCountChanged: rebuildNetworks()
  onNetworksModelChanged: rebuildNetworks()
  onNetworksCountChanged: rebuildNetworks()
  onWifiDeviceChanged: {
    applyScanner();
    rebuildNetworks();
  }

  function modelItems(modelObj: var): var {
    if (!modelObj)
      return [];
    if (Array.isArray(modelObj))
      return modelObj;
    if (typeof modelObj.count === "number" && typeof modelObj.get === "function") {
      const items = [];
      for (let i = 0; i < modelObj.count; i++)
        items.push(modelObj.get(i));
      return items;
    }
    if (modelObj.values !== undefined)
      return modelObj.values;
    return [];
  }

  function clearConnectError(): void {
    connectError = "";
    errorSsid = "";
  }

  function toggleWifi(): void {
    Networking.wifiEnabled = !Networking.wifiEnabled;
  }

  function applyScanner(): void {
    if (!wifiDevice)
      return;
    const want = wifiEnabled && (scanWanted || scanBurst);
    if (wifiDevice.scannerEnabled !== want)
      wifiDevice.scannerEnabled = want;
  }

  function startScan(): void {
    scanWanted = true;
    applyScanner();
  }

  function stopScan(): void {
    burstTimer.stop();
    scanWanted = false;
    scanBurst = false;
    applyScanner();
  }

  function scanWifi(): void {
    if (!wifiDevice || !wifiEnabled)
      return;
    scanBurst = true;
    burstTimer.restart();
    applyScanner();
  }

  function rescanWifi(): void {
    if (!wifiDevice || !wifiEnabled)
      return;
    scanBurst = true;
    burstTimer.restart();
    if (wifiDevice.scannerEnabled) {
      wifiDevice.scannerEnabled = false;
      rescanTimer.restart();
    } else {
      applyScanner();
    }
  }

  function rebuildNetworks(): void {
    if (!wifiDevice || !wifiEnabled) {
      wifiNetworks = [];
      ssid = "";
      return;
    }

    const raw = modelItems(wifiDevice.networks);
    const bySsid = {};
    let activeSsid = "";

    for (let i = 0; i < raw.length; i++) {
      const net = raw[i];
      const name = net ? (net.name || "") : "";
      if (!name)
        continue;

      const inUse = Boolean(net.connected);
      if (inUse)
        activeSsid = name;

      const known = Boolean(net.known);
      const secure = net.security !== undefined ? net.security !== WifiSecurityType.Open : !known;
      const prev = bySsid[name];

      if (!prev || inUse || (known && !prev.known)) {
        bySsid[name] = {
          ssid: name,
          inUse: inUse,
          known: known,
          secure: secure,
          network: net
        };
      }
    }

    ssid = activeSsid;
    if (connectingSsid && activeSsid === connectingSsid) {
      connectingSsid = "";
      previousSsid = "";
      connectTimer.stop();
      clearConnectError();
    } else if (previousSsid && activeSsid === previousSsid) {
      previousSsid = "";
    }

    const pinnedSsid = (previousSsid.length > 0 && previousSsid !== errorSsid) ? previousSsid : ((activeSsid && activeSsid !== errorSsid) ? activeSsid : "");
    const list = Object.keys(bySsid).map(k => bySsid[k]);
    list.sort((a, b) => {
      const aTop = a.ssid === pinnedSsid && a.ssid !== connectingSsid && a.ssid !== errorSsid;
      const bTop = b.ssid === pinnedSsid && b.ssid !== connectingSsid && b.ssid !== errorSsid;
      if (aTop !== bTop)
        return aTop ? -1 : 1;
      return a.ssid.localeCompare(b.ssid);
    });
    wifiNetworks = list;
  }

  function findNetwork(targetSsid: string): var {
    for (let i = 0; i < wifiNetworks.length; i++) {
      if (wifiNetworks[i].ssid === targetSsid)
        return wifiNetworks[i].network;
    }
    return null;
  }

  function connectWifi(targetSsid: string, password: string): void {
    const net = findNetwork(targetSsid);
    if (!net || connectingSsid.length > 0)
      return;

    clearConnectError();
    previousSsid = (isWifi && ssid && ssid !== targetSsid) ? ssid : "";
    connectingSsid = targetSsid;
    connectTimer.restart();

    if (password && typeof net.connectWithPsk === "function")
      void net.connectWithPsk(password);
    else if (typeof net.connect === "function")
      void net.connect();
  }

  function rollbackToPrevious(prevSsid: string): void {
    if (!prevSsid || root.ssid === prevSsid)
      return;
    const prevNet = findNetwork(prevSsid);
    if (prevNet && !prevNet.connected && typeof prevNet.connect === "function")
      void prevNet.connect();
  }

  function cancelConnectingWifi(targetSsid: string): void {
    connectTimer.stop();
    const prev = previousSsid;
    connectingSsid = "";
    previousSsid = "";
    clearConnectError();
    if (targetSsid)
      disconnectWifi(targetSsid);
    rollbackToPrevious(prev);
    rebuildNetworks();
  }

  function disconnectWifi(targetSsid: string): void {
    const net = findNetwork(targetSsid);
    if (net && typeof net.disconnect === "function") {
      void net.disconnect();
      return;
    }
    if (targetSsid) {
      wifiActionProc.command = ["nmcli", "connection", "down", "id", targetSsid];
      wifiActionProc.running = true;
    }
  }

  function forgetWifi(targetSsid: string): void {
    const net = findNetwork(targetSsid);
    if (net && typeof net.forget === "function") {
      void net.forget();
      rebuildNetworks();
      return;
    }
    if (targetSsid) {
      wifiActionProc.command = ["nmcli", "connection", "delete", "id", targetSsid];
      wifiActionProc.running = true;
    }
  }

  function formatFailReason(reason: int): string {
    const reasonText = (typeof ConnectionFailReason !== "undefined" && ConnectionFailReason.toString) ? ConnectionFailReason.toString(reason) : String(reason);
    const msg = reasonText.toLowerCase();

    if (msg.includes("secret") || msg.includes("psk") || msg.includes("auth") || msg.includes("password") || msg.includes("no_secrets"))
      return "Incorrect password";
    return reasonText || "Failed to connect";
  }

  Process {
    id: vpnStatusProc
    command: ["sh", "-c", "nmcli -t -f TYPE,STATE connection show --active 2>/dev/null; echo '---IFACES---'; ls -1 /sys/class/net 2>/dev/null"]
    stdout: StdioCollector {
      onStreamFinished: {
        const parts = String(text || "").split("---IFACES---");
        const nmLines = (parts[0] || "").split("\n");
        let active = false;
        for (let i = 0; i < nmLines.length; i++) {
          const cols = nmLines[i].trim().toLowerCase().split(":");
          if (cols.length >= 2 && (cols[0] === "vpn" || cols[0] === "wireguard") && cols[1] === "activated") {
            active = true;
            break;
          }
        }
        if (!active && parts.length > 1) {
          const ifaces = parts[1].split("\n");
          for (let j = 0; j < ifaces.length; j++) {
            const name = ifaces[j].trim().toLowerCase();
            if (/^(tun|tap|wg|proton|mullvad|tailscale)\d*/.test(name)) {
              active = true;
              break;
            }
          }
        }
        root.vpnConnected = active;
      }
    }
  }

  Process {
    id: vpnMonitorProc
    command: ["ip", "monitor", "link"]
    running: true
    stdout: SplitParser {
      onRead: () => vpnDebounceTimer.restart()
    }
  }

  Timer {
    id: vpnDebounceTimer
    interval: 500
    repeat: false
    onTriggered: root.refreshVpnStatus()
  }

  Process {
    id: wifiActionProc
    running: false
    onExited: root.rebuildNetworks()
  }

  Timer {
    id: burstTimer
    interval: 12000
    repeat: false
    onTriggered: {
      root.scanBurst = false;
      root.applyScanner();
    }
  }

  Timer {
    id: rescanTimer
    interval: 250
    repeat: false
    onTriggered: root.applyScanner()
  }

  Timer {
    id: connectTimer
    interval: 15000
    repeat: false
    onTriggered: {
      if (!root.connectingSsid)
        return;
      const failedSsid = root.connectingSsid;
      const prev = root.previousSsid;
      root.connectingSsid = "";
      root.errorSsid = failedSsid;
      root.connectError = "Connection timed out";
      root.rollbackToPrevious(prev);
    }
  }

  Instantiator {
    model: root.networksModel
    onObjectAdded: () => root.rebuildNetworks()
    onObjectRemoved: () => root.rebuildNetworks()

    delegate: Connections {
      id: networkDelegate
      required property var modelData
      readonly property string networkName: modelData ? (modelData.name || "") : ""
      target: networkDelegate.modelData || null

      function onConnectionFailed(reason: int): void {
        const targetName = networkDelegate.networkName;
        if (targetName && targetName === root.connectingSsid) {
          connectTimer.stop();
          root.connectingSsid = "";
          root.errorSsid = targetName;
          root.connectError = root.formatFailReason(reason);

          const prev = root.previousSsid;
          root.rollbackToPrevious(prev);
        }
        root.rebuildNetworks();
      }

      function onConnectedChanged(): void {
        root.rebuildNetworks();
      }

      function onKnownChanged(): void {
        root.rebuildNetworks();
      }
    }
  }

  Connections {
    target: Networking
    function onWifiEnabledChanged(): void {
      root.applyScanner();
      root.rebuildNetworks();
    }
  }

  Component.onCompleted: {
    applyScanner();
    rebuildNetworks();
    refreshVpnStatus();
  }
}
