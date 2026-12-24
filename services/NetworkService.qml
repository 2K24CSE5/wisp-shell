pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
  id: root

  readonly property bool connected: activeType !== "none"
  readonly property bool isEthernet: activeType === "ethernet"
  readonly property bool isWifi: activeType === "wifi"

  property bool wifiEnabled: false
  property string activeType: "none"
  property string ssid: ""

  property var wifiNetworks: []
  property bool scanning: false
  property string connectingSsid: ""
  property string connectError: ""
  property string errorSsid: ""

  readonly property string iconName: {
    if (isEthernet)
      return "settings_ethernet";
    if (isWifi)
      return "wifi";
    return "wifi_off";
  }

  function refresh(): void {
    if (!activeQueryProc.running)
      activeQueryProc.running = true;
    if (!wifiStateProc.running)
      wifiStateProc.running = true;
  }

  function clearConnectError(): void {
    root.connectError = "";
    root.errorSsid = "";
  }

  function toggleWifi(): void {
    if (wifiToggleProc.running)
      return;
    const nextState = root.wifiEnabled ? "off" : "on";
    wifiToggleProc.command = ["nmcli", "radio", "wifi", nextState];
    wifiToggleProc.running = true;
  }

  function scanWifi(): void {
    if (wifiListProc.running)
      return;
    root.scanning = true;
    wifiListProc.command = ["nmcli", "-t", "-f", "IN-USE,SSID,SIGNAL,SECURITY", "dev", "wifi", "list", "--rescan", "auto"];
    wifiListProc.running = true;
  }

  function rescanWifi(): void {
    if (wifiListProc.running)
      return;
    root.scanning = true;
    wifiListProc.command = ["nmcli", "-t", "-f", "IN-USE,SSID,SIGNAL,SECURITY", "dev", "wifi", "list", "--rescan", "yes"];
    wifiListProc.running = true;
  }

  function connectWifi(targetSsid: string, password: string): void {
    if (!targetSsid || connectProc.running)
      return;
    root.clearConnectError();
    root.connectingSsid = targetSsid;
    connectProc.errBuffer = "";
    if (password && password.length > 0)
      connectProc.command = ["nmcli", "dev", "wifi", "connect", targetSsid, "password", password];
    else
      connectProc.command = ["nmcli", "dev", "wifi", "connect", targetSsid];
    connectProc.running = true;
  }

  function signalIcon(signal: int): string {
    if (signal >= 75)
      return "signal_wifi_4_bar";
    if (signal >= 50)
      return "network_wifi_3_bar";
    if (signal >= 25)
      return "network_wifi_2_bar";
    return "network_wifi_1_bar";
  }

  Component.onCompleted: refresh()

  Process {
    id: monitorProc
    command: ["nmcli", "monitor"]
    running: true

    stdout: SplitParser {
      onRead: data => {
        if (data && data.trim().length > 0)
          debounceTimer.restart();
      }
    }

    onExited: (exitCode, exitStatus) => restartTimer.restart()
  }

  Timer {
    id: debounceTimer
    interval: 150
    repeat: false
    onTriggered: root.refresh()
  }

  Timer {
    id: restartTimer
    interval: 2000
    repeat: false
    onTriggered: {
      if (!monitorProc.running)
        monitorProc.running = true;
    }
  }

  Process {
    id: wifiStateProc
    command: ["nmcli", "radio", "wifi"]
    property string buffer: ""

    stdout: SplitParser {
      onRead: data => wifiStateProc.buffer += data
    }

    onExited: (exitCode, exitStatus) => {
      root.wifiEnabled = wifiStateProc.buffer.trim().toLowerCase() === "enabled";
      wifiStateProc.buffer = "";
      if (!root.wifiEnabled)
        root.wifiNetworks = [];
    }
  }

  Process {
    id: wifiToggleProc
    running: false
    onExited: (exitCode, exitStatus) => debounceTimer.restart()
  }

  Process {
    id: wifiListProc
    running: false
    property string buffer: ""

    stdout: SplitParser {
      onRead: data => wifiListProc.buffer += data + "\n"
    }

    onExited: (exitCode, exitStatus) => {
      const lines = wifiListProc.buffer.trim().split("\n");
      wifiListProc.buffer = "";
      root.scanning = false;

      const bySsid = {};
      for (let i = 0; i < lines.length; i++) {
        const line = lines[i].trim();
        if (!line)
          continue;
        const parts = line.split(":");
        if (parts.length < 4)
          continue;

        const inUse = parts[0] === "*";
        const security = parts[parts.length - 1] || "";
        const signal = parseInt(parts[parts.length - 2], 10) || 0;
        const netSsid = parts.slice(1, parts.length - 2).join(":");
        if (!netSsid)
          continue;

        const existing = bySsid[netSsid];
        if (!existing || inUse || (!existing.inUse && signal > existing.signal)) {
          bySsid[netSsid] = {
            ssid: netSsid,
            signal: signal,
            inUse: inUse,
            secure: security.length > 0 && security !== "--"
          };
        }
      }

      const list = Object.keys(bySsid).map(k => bySsid[k]);
      list.sort((a, b) => {
        if (a.inUse !== b.inUse)
          return a.inUse ? -1 : 1;
        return b.signal - a.signal;
      });
      root.wifiNetworks = list;
    }
  }

  Process {
    id: connectProc
    running: false
    property string errBuffer: ""

    stderr: SplitParser {
      onRead: data => connectProc.errBuffer += data + "\n"
    }

    onExited: (exitCode, exitStatus) => {
      const target = root.connectingSsid;
      const rawErr = connectProc.errBuffer.trim();
      connectProc.errBuffer = "";
      root.connectingSsid = "";

      if (exitCode !== 0) {
        root.errorSsid = target;
        const cleaned = rawErr.replace(/^Error:\s*/i, "");
        if (cleaned.toLowerCase().indexOf("secrets") !== -1 || cleaned.toLowerCase().indexOf("password") !== -1)
          root.connectError = "Incorrect password";
        else
          root.connectError = cleaned.length > 0 ? cleaned.split("\n")[0] : "Failed to connect";
      } else {
        root.clearConnectError();
        debounceTimer.restart();
        root.scanWifi();
      }
    }
  }

  Process {
    id: activeQueryProc
    command: ["nmcli", "-t", "-f", "TYPE,STATE", "con", "show", "--active"]
    property string buffer: ""

    stdout: SplitParser {
      onRead: data => activeQueryProc.buffer += data + "\n"
    }

    onExited: (exitCode, exitStatus) => {
      const lines = activeQueryProc.buffer.trim().split("\n");
      activeQueryProc.buffer = "";

      let hasEthernet = false;
      let hasWifi = false;

      for (let i = 0; i < lines.length; i++) {
        const line = lines[i].trim();
        if (!line)
          continue;
        const parts = line.split(":");
        const type = parts[0] || "";
        const state = parts[1] || "";
        if (state === "activated") {
          if (type.indexOf("ethernet") !== -1)
            hasEthernet = true;
          else if (type.indexOf("wireless") !== -1 || type === "wifi")
            hasWifi = true;
        }
      }

      if (hasEthernet) {
        root.activeType = "ethernet";
        root.ssid = "";
      } else if (hasWifi) {
        root.activeType = "wifi";
        if (!ssidQueryProc.running)
          ssidQueryProc.running = true;
      } else {
        root.activeType = "none";
        root.ssid = "";
      }
    }
  }

  Process {
    id: ssidQueryProc
    command: ["nmcli", "-t", "-f", "ACTIVE,SSID", "dev", "wifi"]
    property string buffer: ""

    stdout: SplitParser {
      onRead: data => ssidQueryProc.buffer += data + "\n"
    }

    onExited: (exitCode, exitStatus) => {
      const lines = ssidQueryProc.buffer.trim().split("\n");
      ssidQueryProc.buffer = "";

      for (let i = 0; i < lines.length; i++) {
        const line = lines[i].trim();
        if (line.startsWith("yes:")) {
          const parts = line.split(":");
          root.ssid = parts[1] || "";
          return;
        }
      }
    }
  }
}
