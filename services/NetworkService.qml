pragma ComponentBehavior: Bound
pragma Singleton
import Quickshell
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
  // The wifi list is only filled while the device's scanner is enabled
  readonly property bool scanning: Boolean(wifiDevice && wifiDevice.scannerEnabled)
  readonly property string activeType: isEthernet ? "ethernet" : (isWifi ? "wifi" : "none")
  readonly property string iconName: isEthernet ? "settings_ethernet" : (isWifi ? "wifi" : "wifi_off")

  property string ssid: ""
  property string previousSsid: ""
  property var wifiNetworks: []
  property string connectingSsid: ""
  property string connectError: ""
  property string errorSsid: ""
  // Scanner requests: the wifi popup is open, or a one-off scan was asked for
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

  // Turns the device scanner on or off to match what is currently wanted
  function applyScanner(): void {
    if (!wifiDevice)
      return;
    const want = wifiEnabled && (scanWanted || scanBurst);
    if (wifiDevice.scannerEnabled !== want)
      wifiDevice.scannerEnabled = want;
  }

  // Keep scanning while the wifi popup is open
  function startScan(): void {
    scanWanted = true;
    applyScanner();
  }

  function stopScan(): void {
    scanWanted = false;
    applyScanner();
  }

  // One-off scan that stops by itself
  function scanWifi(): void {
    if (!wifiDevice || !wifiEnabled)
      return;
    scanBurst = true;
    burstTimer.restart();
    applyScanner();
  }

  // Restart the scanner to get fresh results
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
    }

    const list = Object.keys(bySsid).map(k => bySsid[k]);
    list.sort((a, b) => (a.inUse !== b.inUse) ? (a.inUse ? -1 : 1) : a.ssid.localeCompare(b.ssid));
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

  function formatFailReason(reason: int): string {
    const reasonText = (typeof ConnectionFailReason !== "undefined" && ConnectionFailReason.toString) ? ConnectionFailReason.toString(reason) : String(reason);
    const msg = reasonText.toLowerCase();

    if (msg.includes("secret") || msg.includes("psk") || msg.includes("auth") || msg.includes("password") || msg.includes("no_secrets"))
      return "Incorrect password";
    return reasonText || "Failed to connect";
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
      root.previousSsid = "";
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
      target: networkDelegate.modelData

      function onConnectionFailed(reason: int): void {
        const targetName = networkDelegate.networkName;
        if (targetName && targetName === root.connectingSsid) {
          connectTimer.stop();
          root.connectingSsid = "";
          root.errorSsid = targetName;
          root.connectError = root.formatFailReason(reason);

          const prev = root.previousSsid;
          root.previousSsid = "";
          root.rollbackToPrevious(prev);
        }
        root.rebuildNetworks();
      }

      function onConnectedChanged(): void {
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
  }
}
