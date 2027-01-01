pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.configs

Singleton {
  id: root

  // ── Saved Wi-Fi Profiles ──────────────────────────────────────────────
  property var savedProfiles: []

  function refreshSavedProfiles(): void {
    if (savedProfilesProc.running)
      return;
    savedProfilesProc.running = true;
  }

  function parseSavedProfiles(raw: string): void {
    const lines = String(raw || "").split("\n");
    const list = [];
    const seen = {};
    for (let i = 0; i < lines.length; i++) {
      const line = lines[i].trim();
      if (!line)
        continue;
      const idx = line.lastIndexOf(":");
      if (idx <= 0)
        continue;
      const name = line.slice(0, idx).replace(/\\:/g, ":").trim();
      const type = line.slice(idx + 1).trim();
      if (type !== "802-11-wireless" || !name || seen[name])
        continue;
      seen[name] = true;
      list.push({ name: name });
    }
    list.sort((a, b) => {
      const aConn = a.name === NetworkService.ssid;
      const bConn = b.name === NetworkService.ssid;
      if (aConn !== bConn)
        return aConn ? -1 : 1;
      return a.name.localeCompare(b.name);
    });
    savedProfiles = list;
  }

  function isProfileInRange(name: string): bool {
    const nets = NetworkService.wifiNetworks;
    for (let i = 0; i < nets.length; i++) {
      if (nets[i].ssid === name)
        return true;
    }
    return false;
  }

  function forgetProfile(name: string): void {
    if (!name || forgetProfileProc.running)
      return;
    forgetProfileProc.command = ["nmcli", "connection", "delete", "id", name];
    forgetProfileProc.running = true;
  }

  Process {
    id: savedProfilesProc
    command: ["nmcli", "-t", "-f", "NAME,TYPE", "connection", "show"]
    stdout: StdioCollector {
      onStreamFinished: root.parseSavedProfiles(text)
    }
  }

  Process {
    id: forgetProfileProc
    onExited: {
      NetworkService.rebuildNetworks();
      root.refreshSavedProfiles();
    }
  }

  // ── Hidden Wi-Fi Connection ───────────────────────────────────────────
  property bool hiddenConnecting: false
  property string hiddenErrorText: ""
  signal hiddenConnected()

  function connectHidden(ssid: string, securityMode: string, password: string): void {
    const cleanSsid = String(ssid || "").trim();
    if (!cleanSsid || hiddenConnecting) {
      if (!cleanSsid)
        hiddenErrorText = "Enter a network name (SSID)";
      return;
    }
    if (securityMode === "wpa" && password.length < 8) {
      hiddenErrorText = "Password must be at least 8 characters";
      return;
    }
    hiddenErrorText = "";
    hiddenConnecting = true;
    const cmd = ["nmcli", "device", "wifi", "connect", cleanSsid, "hidden", "yes"];
    if (securityMode === "wpa" && password.length > 0) {
      cmd.push("password");
      cmd.push(password);
    }
    hiddenConnectProc.command = cmd;
    hiddenConnectProc.running = true;
  }

  Process {
    id: hiddenConnectProc
    property string errBuf: ""
    stderr: StdioCollector {
      onStreamFinished: hiddenConnectProc.errBuf = String(text || "").trim()
    }
    onExited: exitCode => {
      root.hiddenConnecting = false;
      if (exitCode === 0) {
        root.hiddenErrorText = "";
        NetworkService.rebuildNetworks();
        root.hiddenConnected();
      } else {
        root.hiddenErrorText = hiddenConnectProc.errBuf || "Failed to connect to hidden network";
      }
      hiddenConnectProc.errBuf = "";
    }
  }

  // ── VPN Profiles & Actions ────────────────────────────────────────────
  property var vpnProfiles: []
  property bool vpnLoading: false
  property string vpnBusyName: ""
  property string vpnErrorName: ""
  property string vpnErrorText: ""
  property string vpnCredsTargetName: ""
  property string vpnPendingConnectName: ""
  property string vpnActionKind: ""

  function refreshVpnProfiles(): void {
    if (vpnProfilesProc.running)
      return;
    vpnLoading = true;
    vpnProfilesProc.running = true;
  }

  function parseVpnProfiles(raw: string): void {
    vpnLoading = false;
    const lines = String(raw || "").split("\n");
    const list = [];
    for (let i = 0; i < lines.length; i++) {
      const line = lines[i].trim();
      if (!line)
        continue;
      const lastIdx = line.lastIndexOf(":");
      if (lastIdx <= 0)
        continue;
      const stateStr = line.slice(lastIdx + 1).trim().toLowerCase();
      const rest = line.slice(0, lastIdx);
      const typeIdx = rest.lastIndexOf(":");
      if (typeIdx <= 0)
        continue;
      const type = rest.slice(typeIdx + 1).trim().toLowerCase();
      const name = rest.slice(0, typeIdx).replace(/\\:/g, ":").trim();
      if ((type !== "vpn" && type !== "wireguard") || !name)
        continue;
      list.push({
        name: name,
        type: type,
        active: stateStr === "activated",
        activating: stateStr === "activating"
      });
    }
    list.sort((a, b) => {
      if (a.active !== b.active)
        return a.active ? -1 : 1;
      return a.name.localeCompare(b.name);
    });
    vpnProfiles = list;
    let anyActive = false;
    for (let i = 0; i < list.length; i++) {
      if (list[i].active) {
        anyActive = true;
        break;
      }
    }
    NetworkService.vpnConnected = anyActive;
  }

  function formatVpnError(rawErr: string): string {
    const cleaned = String(rawErr || "").replace(/^Error:\s*/i, "").trim();
    const lower = cleaned.toLowerCase();
    if (!cleaned)
      return "VPN connection failed";
    if (lower.indexOf("timed out") !== -1 || lower.indexOf("timeout") !== -1)
      return "Connection timed out";
    if (lower.indexOf("no network") !== -1 || lower.indexOf("unreachable") !== -1 || lower.indexOf("no route") !== -1)
      return "Network unreachable — check your internet connection";
    if (lower.indexOf("could not resolve") !== -1 || lower.indexOf("dns") !== -1 || lower.indexOf("name or service not known") !== -1)
      return "Could not resolve VPN server address";
    if (lower.indexOf("service stopped") !== -1 || lower.indexOf("plugin failed") !== -1)
      return "VPN service stopped unexpectedly";
    if (lower.indexOf("secret") !== -1 || lower.indexOf("password") !== -1 || lower.indexOf("agent") !== -1 || lower.indexOf("auth") !== -1)
      return "Authentication failed — check username and password";
    if (lower.indexOf("permission") !== -1 || lower.indexOf("not authorized") !== -1)
      return "Permission denied by NetworkManager";
    return cleaned.split("\n")[0];
  }

  function toggleVpnProfile(name: string, isActive: bool): void {
    if (!name || vpnActionProc.running)
      return;
    vpnErrorText = "";
    vpnBusyName = name;
    vpnActionKind = isActive ? "down" : "up";
    if (!isActive)
      vpnConnectTimer.restart();
    vpnActionProc.command = ["nmcli", "connection", isActive ? "down" : "up", "id", name];
    vpnActionProc.running = true;
  }

  function saveVpnCredentialsAndConnect(name: string, username: string, password: string): void {
    if (!name || !password || vpnActionProc.running)
      return;
    const trimmedUser = username.trim();
    if (trimmedUser.length > 0) {
      const nextUsers = Object.assign({}, NetworkService.vpnUsernames || {});
      nextUsers[name] = trimmedUser;
      NetworkService.vpnUsernames = nextUsers;
    }
    vpnErrorText = "";
    vpnBusyName = name;
    vpnPendingConnectName = name;
    vpnActionKind = "creds";
    const cmd = ["nmcli", "connection", "modify", "id", name];
    if (trimmedUser.length > 0) {
      cmd.push("vpn.user-name");
      cmd.push(trimmedUser);
    }
    cmd.push("+vpn.data");
    cmd.push("password-flags=0");
    cmd.push("vpn.secrets");
    cmd.push("password=" + password);
    vpnActionProc.command = cmd;
    vpnActionProc.running = true;
  }

  function cancelVpnConnecting(name: string): void {
    vpnConnectTimer.stop();
    if (vpnActionProc.running)
      vpnActionProc.running = false;
    vpnActionKind = "";
    vpnPendingConnectName = "";
    vpnBusyName = "";
    vpnErrorText = "";
    if (name) {
      cancelVpnProc.command = ["nmcli", "connection", "down", "id", name];
      cancelVpnProc.running = true;
    } else {
      refreshVpnProfiles();
    }
  }

  function deleteVpnProfile(name: string): void {
    if (!name || vpnActionProc.running)
      return;
    vpnErrorText = "";
    if (vpnCredsTargetName === name)
      vpnCredsTargetName = "";
    if (NetworkService.vpnUsernames && NetworkService.vpnUsernames[name] !== undefined) {
      const nextUsers = Object.assign({}, NetworkService.vpnUsernames);
      delete nextUsers[name];
      NetworkService.vpnUsernames = nextUsers;
    }
    vpnBusyName = name;
    vpnActionKind = "delete";
    vpnActionProc.command = ["nmcli", "connection", "delete", "id", name];
    vpnActionProc.running = true;
  }

  function importVpnProfile(rawPath: string): void {
    const cleanPath = String(rawPath || "").replace(/^file:\/\//, "").trim();
    if (!cleanPath || vpnActionProc.running)
      return;
    const baseName = cleanPath.split("/").pop().replace(/\.(ovpn|conf)$/i, "").trim();
    for (let i = 0; i < vpnProfiles.length; i++) {
      if (String(vpnProfiles[i].name || "").toLowerCase() === baseName.toLowerCase()) {
        vpnErrorName = "";
        vpnErrorText = "Profile \"" + baseName + "\" already exists";
        return;
      }
    }
    const lower = cleanPath.toLowerCase();
    const vpnType = lower.endsWith(".conf") ? "wireguard" : "openvpn";
    vpnErrorName = "";
    vpnErrorText = "";
    vpnLoading = true;
    vpnActionKind = "import";
    vpnActionProc.command = ["nmcli", "connection", "import", "type", vpnType, "file", cleanPath];
    vpnActionProc.running = true;
  }

  Process {
    id: vpnProfilesProc
    command: ["nmcli", "-t", "-f", "NAME,TYPE,STATE", "connection", "show"]
    stdout: StdioCollector {
      onStreamFinished: root.parseVpnProfiles(text)
    }
    onExited: exitCode => {
      if (exitCode !== 0)
        root.vpnLoading = false;
    }
  }

  Timer {
    id: vpnConnectTimer
    interval: 25000
    repeat: false
    onTriggered: {
      if (!vpnActionProc.running || (root.vpnActionKind !== "up" && root.vpnActionKind !== "up_after_creds"))
        return;
      const timedOutName = root.vpnBusyName;
      vpnActionProc.running = false;
      root.vpnActionKind = "";
      root.vpnPendingConnectName = "";
      root.vpnBusyName = "";
      root.vpnErrorName = timedOutName;
      root.vpnErrorText = "Connection timed out";
      if (timedOutName) {
        cancelVpnProc.command = ["nmcli", "connection", "down", "id", timedOutName];
        cancelVpnProc.running = true;
      } else {
        root.refreshVpnProfiles();
      }
    }
  }

  Process {
    id: cancelVpnProc
    running: false
    onExited: root.refreshVpnProfiles()
  }

  Process {
    id: vpnActionProc
    property string errBuf: ""
    stderr: StdioCollector {
      onStreamFinished: vpnActionProc.errBuf = String(text || "").trim()
    }
    onExited: exitCode => {
      vpnConnectTimer.stop();
      const err = vpnActionProc.errBuf;
      const kind = root.vpnActionKind;
      const target = root.vpnPendingConnectName;
      const failedName = root.vpnBusyName;
      vpnActionProc.errBuf = "";
      root.vpnActionKind = "";

      if (kind === "creds" && exitCode === 0 && target.length > 0) {
        root.vpnPendingConnectName = "";
        root.vpnCredsTargetName = "";
        root.vpnActionKind = "up_after_creds";
        vpnConnectTimer.restart();
        vpnActionProc.command = ["nmcli", "connection", "up", "id", target];
        vpnActionProc.running = true;
        return;
      }

      root.vpnPendingConnectName = "";
      if (exitCode !== 0) {
        const lowerErr = err.toLowerCase();
        const isAuthErr = lowerErr.indexOf("secret") !== -1 || lowerErr.indexOf("password") !== -1 || lowerErr.indexOf("agent") !== -1 || lowerErr.indexOf("auth") !== -1;
        if (kind === "up_after_creds" && failedName && isAuthErr) {
          root.vpnCredsTargetName = failedName;
          root.vpnErrorName = failedName;
          root.vpnErrorText = "Authentication failed — check username and password";
        } else if (kind === "up" && failedName && isAuthErr) {
          root.vpnCredsTargetName = failedName;
          root.vpnErrorName = failedName;
          root.vpnErrorText = "Enter username and password to connect";
        } else if (kind.length > 0) {
          root.vpnErrorName = kind === "import" ? "" : failedName;
          root.vpnErrorText = root.formatVpnError(err);
        }
      } else if (kind === "up" || kind === "up_after_creds") {
        root.vpnCredsTargetName = "";
        if (root.vpnErrorName === failedName) {
          root.vpnErrorName = "";
          root.vpnErrorText = "";
        }
      }
      root.vpnBusyName = "";
      root.refreshVpnProfiles();
    }
  }

  // ── Network Details & Connection Modification ─────────────────────────
  property string ifaceName: ""
  property string ifaceType: ""
  property string stateText: ""
  property string connectionName: ""
  property string macAddress: ""
  property string ipv4Address: ""
  property string ipv4Gateway: ""
  property string ipv4Dns: ""
  property string ipv6Address: ""
  property string linkSpeed: ""
  property string signalText: ""
  property string securityText: ""
  property bool autoConnect: true
  property string meteredMode: "unknown"
  property string macMode: "preserve"
  property string boundMacAddress: ""
  property var availableMacOptions: []
  property var pendingModifyQueue: []
  property string ipv4Method: "auto"
  property string ipv4CustomAddress: ""
  property string ipv4CustomGateway: ""
  property string ipv4CustomDns: ""
  property string ipv6Method: "auto"
  property string ipv6CustomAddress: ""
  property string ipv6CustomGateway: ""
  property string ipv6CustomDns: ""

  readonly property string macPropKey: ifaceType === "Ethernet" ? "802-3-ethernet.cloned-mac-address" : "802-11-wireless.cloned-mac-address"
  readonly property string macBindPropKey: ifaceType === "Ethernet" ? "802-3-ethernet.mac-address" : "802-11-wireless.mac-address"
  readonly property string targetSsid: NetworkService.detailsTargetSsid
  readonly property bool isTargetOther: targetSsid.length > 0 && targetSsid !== NetworkService.ssid

  function clearDetails(): void {
    ifaceName = "";
    ifaceType = "";
    stateText = "";
    connectionName = "";
    macAddress = "";
    ipv4Address = "";
    ipv4Gateway = "";
    ipv4Dns = "";
    ipv6Address = "";
    linkSpeed = "";
    signalText = "";
    securityText = "";
    autoConnect = true;
    meteredMode = "unknown";
    macMode = "preserve";
    boundMacAddress = "";
    availableMacOptions = [];
    ipv4Method = "auto";
    ipv4CustomAddress = "";
    ipv4CustomGateway = "";
    ipv4CustomDns = "";
    ipv6Method = "auto";
    ipv6CustomAddress = "";
    ipv6CustomGateway = "";
    ipv6CustomDns = "";
  }

  function refreshDetails(): void {
    if (isTargetOther) {
      connectionName = targetSsid;
      ifaceType = "Wi-Fi";
      ifaceName = "";
      ipv4Address = "";
      ipv4Gateway = "";
      ipv4Dns = "";
      ipv6Address = "";
      macAddress = "";
      linkSpeed = "";
      signalText = "";
      securityText = "";
      if (!connPropsProc.running) {
        connPropsProc.command = ["nmcli", "-t", "-f", "connection.autoconnect,connection.metered,802-11-wireless.cloned-mac-address,802-11-wireless.mac-address,ipv4.method,ipv4.addresses,ipv4.gateway,ipv4.dns,ipv6.method,ipv6.addresses,ipv6.gateway,ipv6.dns", "connection", "show", "id", targetSsid];
        connPropsProc.running = true;
      }
      if (!deviceMacsProc.running)
        deviceMacsProc.running = true;
      return;
    }
    if (detailsProc.running)
      return;
    detailsProc.running = true;
  }

  function parseDetails(raw: string): void {
    const text = String(raw || "").trim();
    if (!text) {
      clearDetails();
      return;
    }

    const blocks = text.split(/\n\s*\n/);
    let chosen = null;
    for (let i = 0; i < blocks.length; i++) {
      const lines = blocks[i].split("\n");
      const map = {};
      const dns = [];
      for (let j = 0; j < lines.length; j++) {
        const line = lines[j];
        const idx = line.indexOf(":");
        if (idx <= 0)
          continue;
        const key = line.slice(0, idx).trim();
        const val = line.slice(idx + 1).replace(/\\:/g, ":").trim();
        if (!val || val === "--")
          continue;
        if (key.indexOf("IP4.DNS[") === 0)
          dns.push(val);
        else if (!map[key])
          map[key] = val;
      }
      if (dns.length > 0)
        map._dns = dns.join(", ");
      const st = String(map["GENERAL.STATE"] || "");
      const devType = String(map["GENERAL.TYPE"] || "");
      if (st.indexOf("100") === 0 || st.indexOf("connected") !== -1) {
        if ((NetworkService.isEthernet && devType === "ethernet") || (NetworkService.isWifi && devType === "wifi")) {
          chosen = map;
          break;
        }
        if (!chosen && devType !== "loopback")
          chosen = map;
      }
    }

    if (!chosen) {
      clearDetails();
      return;
    }

    const nextIface = chosen["GENERAL.DEVICE"] || "";
    const t = String(chosen["GENERAL.TYPE"] || "");
    const nextType = t === "wifi" ? "Wi-Fi" : (t === "ethernet" ? "Ethernet" : t);
    const nextState = String(chosen["GENERAL.STATE"] || "").replace(/^\d+\s*\((.*)\)$/, "$1");
    const nextConn = chosen["GENERAL.CONNECTION"] || NetworkService.ssid || "";
    const nextMac = chosen["GENERAL.HWADDR"] || "";
    const nextIpv4 = chosen["IP4.ADDRESS[1]"] || "";
    const nextGw = chosen["IP4.GATEWAY"] || "";
    const nextDns = chosen._dns || "";
    const nextIpv6 = chosen["IP6.ADDRESS[1]"] || "";
    const nextSpeed = chosen["CAPABILITIES.SPEED"] || "";

    ifaceName = nextIface;
    ifaceType = nextType;
    stateText = nextState;
    connectionName = nextConn;
    macAddress = nextMac;
    ipv4Address = nextIpv4;
    ipv4Gateway = nextGw;
    ipv4Dns = nextDns;
    ipv6Address = nextIpv6;
    if (t === "wifi") {
      if (!linkSpeed)
        linkSpeed = nextSpeed;
      if (!wifiMetaProc.running && nextIface)
        wifiMetaProc.running = true;
    } else {
      linkSpeed = nextSpeed;
      signalText = "";
      securityText = "";
    }
    if (nextConn && !connPropsProc.running) {
      const macKey = nextType === "Ethernet" ? "802-3-ethernet.cloned-mac-address" : "802-11-wireless.cloned-mac-address";
      const macBindKey = nextType === "Ethernet" ? "802-3-ethernet.mac-address" : "802-11-wireless.mac-address";
      connPropsProc.command = ["nmcli", "-t", "-f", "connection.autoconnect,connection.metered," + macKey + "," + macBindKey + ",ipv4.method,ipv4.addresses,ipv4.gateway,ipv4.dns,ipv6.method,ipv6.addresses,ipv6.gateway,ipv6.dns", "connection", "show", "id", nextConn];
      connPropsProc.running = true;
    }
    if (!deviceMacsProc.running)
      deviceMacsProc.running = true;
  }

  function parseDeviceMacs(raw: string): void {
    const wantType = ifaceType === "Ethernet" ? "ethernet" : "wifi";
    const opts = [{ value: "", label: "Any" }];
    const seen = {};
    const blocks = String(raw || "").trim().split(/\n\s*\n/);
    for (let i = 0; i < blocks.length; i++) {
      const lines = blocks[i].split("\n");
      let dev = "";
      let devType = "";
      let hwaddr = "";
      let permHwaddr = "";
      for (let j = 0; j < lines.length; j++) {
        const line = lines[j];
        const idx = line.indexOf(":");
        if (idx <= 0)
          continue;
        const key = line.slice(0, idx).trim();
        const val = line.slice(idx + 1).replace(/\\:/g, ":").trim();
        if (!val || val === "--")
          continue;
        if (key === "GENERAL.DEVICE")
          dev = val;
        else if (key === "GENERAL.TYPE")
          devType = val;
        else if (key === "GENERAL.HWADDR")
          hwaddr = val.toUpperCase();
        else if (key === "GENERAL.PERM-HWADDR")
          permHwaddr = val.toUpperCase();
      }
      const realMac = permHwaddr || hwaddr;
      if (devType === wantType && realMac && !seen[realMac]) {
        seen[realMac] = true;
        opts.push({
          value: realMac,
          label: dev ? (realMac + " (" + dev + ")") : realMac
        });
      }
    }
    availableMacOptions = opts;
  }

  function parseConnProps(raw: string): void {
    const lines = String(raw || "").split("\n");
    for (let i = 0; i < lines.length; i++) {
      const idx = lines[i].indexOf(":");
      if (idx <= 0)
        continue;
      const key = lines[i].slice(0, idx).trim();
      const rawVal = lines[i].slice(idx + 1).replace(/\\:/g, ":").trim();
      const val = rawVal.toLowerCase();
      if (key === "connection.autoconnect")
        autoConnect = (val === "yes");
      else if (key === "connection.metered")
        meteredMode = (val === "yes" || val === "no") ? val : "unknown";
      else if (key === "802-11-wireless.cloned-mac-address" || key === "802-3-ethernet.cloned-mac-address") {
        if (val === "random" || val === "permanent" || val === "stable" || /^([0-9a-f]{2}:){5}[0-9a-f]{2}$/.test(val))
          macMode = val;
        else
          macMode = "preserve";
      } else if (key === "802-11-wireless.mac-address" || key === "802-3-ethernet.mac-address")
        boundMacAddress = (rawVal && rawVal !== "--") ? rawVal.toUpperCase() : "";
      else if (key === "ipv4.method")
        ipv4Method = (val === "manual") ? "manual" : "auto";
      else if (key === "ipv4.addresses")
        ipv4CustomAddress = (rawVal && rawVal !== "--") ? rawVal : "";
      else if (key === "ipv4.gateway")
        ipv4CustomGateway = (rawVal && rawVal !== "--") ? rawVal : "";
      else if (key === "ipv4.dns")
        ipv4CustomDns = (rawVal && rawVal !== "--") ? rawVal.split(",").map(s => s.trim()).filter(Boolean).join(", ") : "";
      else if (key === "ipv6.method")
        ipv6Method = (val === "manual" || val === "disabled") ? val : "auto";
      else if (key === "ipv6.addresses")
        ipv6CustomAddress = (rawVal && rawVal !== "--") ? rawVal : "";
      else if (key === "ipv6.gateway")
        ipv6CustomGateway = (rawVal && rawVal !== "--") ? rawVal : "";
      else if (key === "ipv6.dns")
        ipv6CustomDns = (rawVal && rawVal !== "--") ? rawVal.split(",").map(s => s.trim()).filter(Boolean).join(", ") : "";
    }
  }

  function parseWifiMeta(raw: string): void {
    const lines = String(raw || "").split("\n");
    for (let i = 0; i < lines.length; i++) {
      const parts = lines[i].split(":");
      if (parts.length >= 4 && parts[0] === "yes") {
        signalText = parts[1] ? (parts[1] + "%") : "";
        linkSpeed = parts[2] || linkSpeed;
        securityText = parts[3] || "";
        return;
      }
    }
  }

  function enqueueMultiModify(pairs: var): void {
    if (!connectionName || !Array.isArray(pairs) || pairs.length === 0)
      return;
    const cmd = ["nmcli", "connection", "modify", "id", connectionName].concat(pairs);
    if (modifyConnProc.running) {
      pendingModifyQueue.push(cmd);
      return;
    }
    modifyConnProc.command = cmd;
    modifyConnProc.running = true;
  }

  function enqueueModify(propKey: string, propVal: string): void {
    if (!connectionName)
      return;
    const cmd = ["nmcli", "connection", "modify", "id", connectionName, propKey, propVal];
    if (modifyConnProc.running) {
      pendingModifyQueue.push(cmd);
      return;
    }
    modifyConnProc.command = cmd;
    modifyConnProc.running = true;
  }

  function setIpv6Method(nextValue: string): void {
    if (!connectionName)
      return;
    ipv6Method = nextValue;
    if (nextValue === "auto" || nextValue === "disabled") {
      ipv6CustomAddress = "";
      ipv6CustomGateway = "";
      enqueueMultiModify(["ipv6.method", nextValue, "ipv6.addresses", "", "ipv6.gateway", ""]);
    } else {
      enqueueModify("ipv6.method", "manual");
    }
  }

  function saveIpv6Address(raw: string): void {
    if (!connectionName)
      return;
    const val = String(raw || "").trim();
    if (val === ipv6CustomAddress)
      return;
    ipv6CustomAddress = val;
    enqueueModify("ipv6.addresses", val);
  }

  function saveIpv6Gateway(raw: string): void {
    if (!connectionName)
      return;
    const val = String(raw || "").trim();
    if (val === ipv6CustomGateway)
      return;
    ipv6CustomGateway = val;
    enqueueModify("ipv6.gateway", val);
  }

  function saveIpv6Dns(raw: string): void {
    if (!connectionName)
      return;
    const cleaned = String(raw || "").split(/[\s,]+/).map(s => s.trim()).filter(Boolean).join(",");
    ipv6CustomDns = cleaned.replace(/,/g, ", ");
    if (cleaned.length > 0)
      enqueueMultiModify(["ipv6.dns", cleaned, "ipv6.ignore-auto-dns", "yes"]);
    else
      enqueueMultiModify(["ipv6.dns", "", "ipv6.ignore-auto-dns", "no"]);
  }

  function setIpv4Method(nextValue: string): void {
    if (!connectionName)
      return;
    ipv4Method = nextValue;
    if (nextValue === "auto") {
      ipv4CustomAddress = "";
      ipv4CustomGateway = "";
      enqueueMultiModify(["ipv4.method", "auto", "ipv4.addresses", "", "ipv4.gateway", ""]);
    } else {
      enqueueModify("ipv4.method", "manual");
    }
  }

  function saveIpv4Address(raw: string): void {
    if (!connectionName)
      return;
    const val = String(raw || "").trim();
    if (val === ipv4CustomAddress)
      return;
    ipv4CustomAddress = val;
    enqueueModify("ipv4.addresses", val);
  }

  function saveIpv4Gateway(raw: string): void {
    if (!connectionName)
      return;
    const val = String(raw || "").trim();
    if (val === ipv4CustomGateway)
      return;
    ipv4CustomGateway = val;
    enqueueModify("ipv4.gateway", val);
  }

  function saveIpv4Dns(raw: string): void {
    if (!connectionName)
      return;
    const cleaned = String(raw || "").split(/[\s,]+/).map(s => s.trim()).filter(Boolean).join(",");
    ipv4CustomDns = cleaned.replace(/,/g, ", ");
    if (cleaned.length > 0)
      enqueueMultiModify(["ipv4.dns", cleaned, "ipv4.ignore-auto-dns", "yes"]);
    else
      enqueueMultiModify(["ipv4.dns", "", "ipv4.ignore-auto-dns", "no"]);
  }

  function setAutoConnect(nextValue: bool): void {
    if (!connectionName)
      return;
    autoConnect = nextValue;
    enqueueModify("connection.autoconnect", nextValue ? "yes" : "no");
  }

  function setMeteredMode(nextValue: string): void {
    if (!connectionName)
      return;
    meteredMode = nextValue;
    enqueueModify("connection.metered", nextValue);
  }

  function setMacMode(nextValue: string): void {
    if (!connectionName)
      return;
    macMode = nextValue;
    enqueueModify(macPropKey, nextValue);
  }

  function setBoundMacAddress(nextValue: string): void {
    if (!connectionName)
      return;
    boundMacAddress = nextValue;
    enqueueModify(macBindPropKey, nextValue);
  }

  Process {
    id: detailsProc
    command: ["nmcli", "-t", "-f", "GENERAL,IP4,IP6,CAPABILITIES", "device", "show"]
    stdout: StdioCollector {
      onStreamFinished: root.parseDetails(text)
    }
  }

  Process {
    id: wifiMetaProc
    command: ["nmcli", "-t", "-f", "ACTIVE,SIGNAL,RATE,SECURITY", "device", "wifi", "list"]
    stdout: StdioCollector {
      onStreamFinished: root.parseWifiMeta(text)
    }
  }

  Process {
    id: deviceMacsProc
    command: ["nmcli", "-t", "-f", "GENERAL.DEVICE,GENERAL.TYPE,GENERAL.HWADDR,GENERAL.PERM-HWADDR", "device", "show"]
    stdout: StdioCollector {
      onStreamFinished: root.parseDeviceMacs(text)
    }
  }

  Process {
    id: connPropsProc
    stdout: StdioCollector {
      onStreamFinished: root.parseConnProps(text)
    }
  }

  Process {
    id: modifyConnProc
    running: false
    onExited: {
      if (root.pendingModifyQueue.length > 0) {
        const nextCmd = root.pendingModifyQueue.shift();
        modifyConnProc.command = nextCmd;
        modifyConnProc.running = true;
      }
    }
  }

  // ── Data Usage ────────────────────────────────────────────────────────
  property var usageInterfaces: []
  property var usageRawByIface: ({})
  property var usageBaselineByIface: ({})
  property double totalRxBytes: 0
  property double totalTxBytes: 0

  property string usageRange: "today"
  property var usageHistoryDaily: ({})
  property var usageHistoryDailyPerApp: ({})
  property var usageHistoryLastByIface: ({})
  property bool usageHistoryLoaded: false
  readonly property string usageHistoryFileUrl: Directory.ready ? Directory.toFileUrl(Directory.networkUsageFile) : ""

  readonly property double rangeRxBytes: usageRange === "session" ? totalRxBytes : sumHistoryRange(usageRangeDays(usageRange)).rx
  readonly property double rangeTxBytes: usageRange === "session" ? totalTxBytes : sumHistoryRange(usageRangeDays(usageRange)).tx
  readonly property double rangeTotalBytes: rangeRxBytes + rangeTxBytes

  readonly property double monthlyTotalBytes: {
    const s = sumHistoryRange(30);
    return s.rx + s.tx;
  }
  readonly property double dataLimitBytes: Math.max(1, Config.networkDataLimitGb) * 1073741824
  readonly property real dataLimitProgress: Config.networkDataLimitEnabled ? Math.min(1.0, monthlyTotalBytes / dataLimitBytes) : 0.0
  readonly property bool dataLimitExceeded: Config.networkDataLimitEnabled && monthlyTotalBytes >= dataLimitBytes
  readonly property bool dataLimitWarning: Config.networkDataLimitEnabled && !dataLimitExceeded && ((monthlyTotalBytes / dataLimitBytes) * 100 >= Config.networkDataWarningPercent)
  property string lastDataLimitAlertKey: ""

  property bool perAppAvailable: false
  property bool perAppDirty: false
  property bool perAppBatchDirty: false
  property double perAppLastSaveMs: 0
  property string perAppStatusText: ""
  property var perAppSessionByName: ({})
  property var perAppLastByKey: ({})
  property var _desktopAppMetaByKey: ({})
  property var _appMetaCache: ({})
  property bool _desktopAppMetaReady: false
  readonly property var perAppItems: buildPerAppItems(usageRange, perAppSessionByName, usageHistoryDailyPerApp)

  function todayKey(): string {
    const d = new Date();
    return d.getFullYear() + "-" + String(d.getMonth() + 1).padStart(2, "0") + "-" + String(d.getDate()).padStart(2, "0");
  }

  function usageRangeDays(range: string): int {
    if (range === "today")
      return 1;
    if (range === "7d")
      return 7;
    return 30;
  }

  function sumHistoryRange(days: int): var {
    let rx = 0;
    let tx = 0;
    const now = new Date();
    for (let i = 0; i < days; i++) {
      const d = new Date(now.getFullYear(), now.getMonth(), now.getDate() - i);
      const key = d.getFullYear() + "-" + String(d.getMonth() + 1).padStart(2, "0") + "-" + String(d.getDate()).padStart(2, "0");
      const entry = usageHistoryDaily[key];
      if (entry) {
        rx += Number(entry.rx) || 0;
        tx += Number(entry.tx) || 0;
      }
    }
    return { rx: rx, tx: tx };
  }

  function sumPerAppHistoryRange(days: int): var {
    const byApp = {};
    const now = new Date();
    for (let i = 0; i < days; i++) {
      const d = new Date(now.getFullYear(), now.getMonth(), now.getDate() - i);
      const key = d.getFullYear() + "-" + String(d.getMonth() + 1).padStart(2, "0") + "-" + String(d.getDate()).padStart(2, "0");
      const dayMap = usageHistoryDailyPerApp[key];
      if (!dayMap || typeof dayMap !== "object")
        continue;
      const apps = Object.keys(dayMap);
      for (let j = 0; j < apps.length; j++) {
        const appName = apps[j];
        const entry = dayMap[appName];
        if (!entry)
          continue;
        if (!byApp[appName])
          byApp[appName] = { rx: 0, tx: 0 };
        byApp[appName].rx += Number(entry.rx) || 0;
        byApp[appName].tx += Number(entry.tx) || 0;
      }
    }
    return byApp;
  }

  function rebuildDesktopAppMeta(): void {
    const map = {};
    const entries = DesktopEntries.applications.values;
    for (let i = 0; i < entries.length; i++) {
      const e = entries[i];
      if (!e)
        continue;
      const name = String(e.name || "").trim();
      if (!name)
        continue;
      const iconName = String(e.icon || "").trim();
      const meta = {
        displayName: name,
        iconSource: iconName.length > 0 ? (Quickshell.iconPath(iconName, true) || "") : ""
      };
      const idKey = String(e.id || "").toLowerCase().replace(/\.desktop$/, "");
      if (idKey && !map[idKey])
        map[idKey] = meta;
      if (idKey && idKey.indexOf(".") !== -1) {
        const tail = idKey.split(".").pop();
        if (tail && !map[tail])
          map[tail] = meta;
      }
      if (e.command && e.command.length > 0) {
        const bin = String(e.command[0] || "").split("/").pop().toLowerCase();
        if (bin && bin !== "env" && bin !== "sh" && bin !== "bash" && !map[bin])
          map[bin] = meta;
      }
      const lowerName = name.toLowerCase();
      if (lowerName && !map[lowerName])
        map[lowerName] = meta;
      const wmClass = String(e.startupClass || "").toLowerCase();
      if (wmClass && !map[wmClass])
        map[wmClass] = meta;
    }
    _desktopAppMetaByKey = map;
    _appMetaCache = ({});
    _desktopAppMetaReady = true;
  }

  function formatAppDisplayName(rawName: string): string {
    const clean = String(rawName || "").trim();
    if (!clean)
      return "Unknown";
    const acronyms = { tcp: "TCP", udp: "UDP", ssh: "SSH", dns: "DNS", vpn: "VPN", http: "HTTP", https: "HTTPS", ftp: "FTP", cli: "CLI", gui: "GUI", url: "URL", git: "Git", api: "API" };
    const words = clean.replace(/[_-]+/g, " ").replace(/\s+/g, " ").split(" ");
    const out = [];
    for (let i = 0; i < words.length; i++) {
      const w = words[i];
      if (!w)
        continue;
      const lw = w.toLowerCase();
      if (acronyms[lw])
        out.push(acronyms[lw]);
      else
        out.push(w.charAt(0).toUpperCase() + w.slice(1));
    }
    return out.length > 0 ? out.join(" ") : clean;
  }

  function resolveAppMeta(rawName: string): var {
    if (!_desktopAppMetaReady)
      rebuildDesktopAppMeta();
    const clean = String(rawName || "").trim();
    const lower = clean.toLowerCase();
    if (_appMetaCache[lower])
      return _appMetaCache[lower];
    const candidates = [lower];
    const stripped = lower.replace(/(-bin|-wrapped|\.bin|\.sh|\.exe)$/, "");
    if (stripped !== lower)
      candidates.push(stripped);
    const dashParts = lower.split("-");
    if (dashParts.length > 2)
      candidates.push(dashParts[0] + "-" + dashParts[1]);
    if (dashParts.length > 1)
      candidates.push(dashParts[0]);
    for (let i = 0; i < candidates.length; i++) {
      const hit = _desktopAppMetaByKey[candidates[i]];
      if (hit) {
        _appMetaCache[lower] = hit;
        return hit;
      }
    }
    const fallback = {
      displayName: formatAppDisplayName(clean),
      iconSource: lower ? (Quickshell.iconPath(lower, true) || "") : ""
    };
    _appMetaCache[lower] = fallback;
    return fallback;
  }

  function isUnattributedAppKey(name: string): bool {
    const clean = String(name || "").trim();
    if (!clean)
      return true;
    const lower = clean.toLowerCase();
    if (lower.indexOf("unknown ") === 0)
      return true;
    if (/^\d{1,3}(?:\.\d{1,3}){3}:\d+/.test(clean))
      return true;
    if (/^[0-9a-f:\[\]]+:\d+-[0-9a-f:\[\]]+:\d+$/i.test(clean))
      return true;
    return false;
  }

  function extractAppName(rawProc: string): string {
    const cleaned = String(rawProc || "").trim().replace(/\/\d+\/\d+$/, "").trim();
    if (!cleaned)
      return "";
    if (cleaned.toLowerCase().indexOf("unknown ") === 0)
      return cleaned;
    const firstToken = cleaned.split(/\s+/)[0] || "";
    return firstToken.split("/").pop().trim();
  }

  function buildPerAppItems(range: string, sessionMap: var, dailyMap: var): var {
    const source = range === "session" ? (sessionMap || {}) : sumPerAppHistoryRange(usageRangeDays(range));
    const names = Object.keys(source);
    const merged = {};
    for (let i = 0; i < names.length; i++) {
      const rawName = names[i];
      const entry = source[rawName];
      const rx = Number(entry && entry.rx) || 0;
      const tx = Number(entry && entry.tx) || 0;
      if (rx + tx <= 0)
        continue;
      const key = extractAppName(rawName) || rawName;
      if (isUnattributedAppKey(key))
        continue;
      if (!merged[key])
        merged[key] = { rx: 0, tx: 0 };
      merged[key].rx += rx;
      merged[key].tx += tx;
    }
    const mergedNames = Object.keys(merged);
    const items = [];
    for (let i = 0; i < mergedNames.length; i++) {
      const name = mergedNames[i];
      const rx = merged[name].rx;
      const tx = merged[name].tx;
      const total = rx + tx;
      if (total > 0) {
        const meta = resolveAppMeta(name);
        items.push({
          name: name,
          displayName: meta.displayName,
          iconSource: meta.iconSource,
          rxBytes: rx,
          txBytes: tx,
          totalBytes: total
        });
      }
    }
    items.sort((a, b) => b.totalBytes - a.totalBytes);
    return items;
  }

  function loadUsageHistory(): void {
    if (!Directory.hasValidFileViewPath(usageHistoryFile))
      return;
    const raw = usageHistoryFile.text().trim();
    if (!raw) {
      usageHistoryDaily = ({});
      usageHistoryDailyPerApp = ({});
      usageHistoryLastByIface = ({});
      usageHistoryLoaded = true;
      return;
    }
    try {
      const parsed = JSON.parse(raw);
      usageHistoryDaily = (parsed && parsed.daily && typeof parsed.daily === "object") ? parsed.daily : ({});
      usageHistoryDailyPerApp = (parsed && parsed.dailyPerApp && typeof parsed.dailyPerApp === "object") ? parsed.dailyPerApp : ({});
      usageHistoryLastByIface = (parsed && parsed.lastByIface && typeof parsed.lastByIface === "object") ? parsed.lastByIface : ({});
    } catch (e) {
      usageHistoryDaily = ({});
      usageHistoryDailyPerApp = ({});
      usageHistoryLastByIface = ({});
    }
    usageHistoryLoaded = true;
  }

  function saveUsageHistory(): void {
    if (!Directory.hasValidFileViewPath(usageHistoryFile))
      return;
    usageHistoryFile.setText(JSON.stringify({
      daily: usageHistoryDaily,
      dailyPerApp: usageHistoryDailyPerApp,
      lastByIface: usageHistoryLastByIface
    }, null, 2) + "\n");
  }

  function prunePerAppHistory(map: var): var {
    const cutoff = new Date();
    cutoff.setDate(cutoff.getDate() - 35);
    const cutoffKey = cutoff.getFullYear() + "-" + String(cutoff.getMonth() + 1).padStart(2, "0") + "-" + String(cutoff.getDate()).padStart(2, "0");
    const keys = Object.keys(map || {});
    for (let i = 0; i < keys.length; i++) {
      if (keys[i] < cutoffKey)
        delete map[keys[i]];
    }
    return map;
  }

  function handlePerAppLine(rawLine: string): void {
    const line = String(rawLine || "").trim();
    if (!line)
      return;
    if (line === "__MISSING__") {
      perAppAvailable = false;
      perAppStatusText = "Install nethogs to view per-app network usage";
      return;
    }
    if (line === "__PERM__") {
      perAppAvailable = false;
      perAppStatusText = "Per-app tracking requires cap_net_raw/cap_net_admin on nethogs";
      return;
    }
    if (line.indexOf("Refreshing:") === 0) {
      perAppAvailable = true;
      if (perAppBatchDirty) {
        perAppBatchDirty = false;
        perAppSessionByName = Object.assign({}, perAppSessionByName || {});
        if (usageHistoryLoaded)
          usageHistoryDailyPerApp = Object.assign({}, usageHistoryDailyPerApp || {});
      }
      if (perAppItems.length === 0)
        perAppStatusText = "No active per-app traffic captured";
      else
        perAppStatusText = "";
      const nowMs = Date.now();
      if (perAppDirty && usageHistoryLoaded && (nowMs - perAppLastSaveMs >= 10000)) {
        perAppDirty = false;
        perAppLastSaveMs = nowMs;
        prunePerAppHistory(usageHistoryDailyPerApp);
        saveUsageHistory();
      }
      return;
    }

    const cols = line.split(/\t+/);
    if (cols.length < 3)
      return;
    const rawProc = cols[0].trim();
    const txRaw = Number(cols[1]);
    const rxRaw = Number(cols[2]);
    if (!rawProc || !Number.isFinite(rxRaw) || !Number.isFinite(txRaw))
      return;
    const appName = extractAppName(rawProc);
    if (isUnattributedAppKey(appName))
      return;

    // nethogs -v 2 reports cumulative totals in exact bytes
    const rxBytes = Math.max(0, rxRaw);
    const txBytes = Math.max(0, txRaw);
    const prev = perAppLastByKey[rawProc];
    const dRx = prev ? (rxBytes >= prev.rx ? rxBytes - prev.rx : rxBytes) : rxBytes;
    const dTx = prev ? (txBytes >= prev.tx ? txBytes - prev.tx : txBytes) : txBytes;
    perAppLastByKey[rawProc] = { rx: rxBytes, tx: txBytes };

    if (dRx <= 0 && dTx <= 0)
      return;

    perAppAvailable = true;
    perAppStatusText = "";
    perAppBatchDirty = true;

    const curSess = perAppSessionByName[appName];
    if (curSess) {
      curSess.rx = (Number(curSess.rx) || 0) + dRx;
      curSess.tx = (Number(curSess.tx) || 0) + dTx;
    } else {
      perAppSessionByName[appName] = { rx: dRx, tx: dTx };
    }

    if (usageHistoryLoaded) {
      const today = todayKey();
      let curDay = usageHistoryDailyPerApp[today];
      if (!curDay) {
        curDay = {};
        usageHistoryDailyPerApp[today] = curDay;
      }
      const curApp = curDay[appName];
      if (curApp) {
        curApp.rx = (Number(curApp.rx) || 0) + dRx;
        curApp.tx = (Number(curApp.tx) || 0) + dTx;
      } else {
        curDay[appName] = { rx: dRx, tx: dTx };
      }
      perAppDirty = true;
    }
  }

  function recordUsageToHistory(nextRaw: var): void {
    const today = todayKey();
    const nextDaily = Object.assign({}, usageHistoryDaily || {});
    const curDay = nextDaily[today] ? { rx: Number(nextDaily[today].rx) || 0, tx: Number(nextDaily[today].tx) || 0 } : { rx: 0, tx: 0 };
    const prevLast = usageHistoryLastByIface || {};
    const keys = Object.keys(nextRaw || {});
    for (let i = 0; i < keys.length; i++) {
      const name = keys[i];
      const cur = nextRaw[name];
      const prev = prevLast[name];
      const dRx = prev ? (cur.rx >= prev.rx ? cur.rx - prev.rx : cur.rx) : cur.rx;
      const dTx = prev ? (cur.tx >= prev.tx ? cur.tx - prev.tx : cur.tx) : cur.tx;
      curDay.rx += dRx;
      curDay.tx += dTx;
    }
    nextDaily[today] = curDay;

    // Prune entries older than 35 days
    const cutoff = new Date();
    cutoff.setDate(cutoff.getDate() - 35);
    const cutoffKey = cutoff.getFullYear() + "-" + String(cutoff.getMonth() + 1).padStart(2, "0") + "-" + String(cutoff.getDate()).padStart(2, "0");
    const dayKeys = Object.keys(nextDaily);
    for (let i = 0; i < dayKeys.length; i++) {
      if (dayKeys[i] < cutoffKey)
        delete nextDaily[dayKeys[i]];
    }

    usageHistoryDaily = nextDaily;
    usageHistoryLastByIface = nextRaw;
    saveUsageHistory();
    checkDataLimitAlert();
  }

  function checkDataLimitAlert(): void {
    if (!Config.networkDataLimitEnabled)
      return;
    const monthKey = todayKey().slice(0, 7);
    if (dataLimitExceeded) {
      const key = monthKey + ":exceeded:" + Config.networkDataLimitGb;
      if (lastDataLimitAlertKey !== key) {
        lastDataLimitAlertKey = key;
        dataLimitNotifyProc.command = ["notify-send", "-u", "critical", "Data Limit Reached", formatBytes(monthlyTotalBytes) + " used of " + Config.networkDataLimitGb + " GiB limit"];
        dataLimitNotifyProc.running = true;
      }
    } else if (dataLimitWarning) {
      const key = monthKey + ":warn:" + Config.networkDataLimitGb + ":" + Config.networkDataWarningPercent;
      if (lastDataLimitAlertKey !== key) {
        lastDataLimitAlertKey = key;
        dataLimitNotifyProc.command = ["notify-send", "Data Usage Warning", formatBytes(monthlyTotalBytes) + " used of " + Config.networkDataLimitGb + " GiB limit"];
        dataLimitNotifyProc.running = true;
      }
    }
  }

  function formatBytes(bytes: double): string {
    if (!Number.isFinite(bytes) || bytes <= 0)
      return "0 B";
    const units = ["B", "KiB", "MiB", "GiB", "TiB"];
    let val = bytes;
    let i = 0;
    while (val >= 1024 && i < units.length - 1) {
      val /= 1024;
      i++;
    }
    return (i === 0 ? Math.round(val) : val.toFixed(val >= 100 ? 0 : (val >= 10 ? 1 : 2))) + " " + units[i];
  }

  function refreshUsage(): void {
    if (Directory.hasValidFileViewPath(usageHistoryFile) && !usageHistoryLoaded)
      usageHistoryFile.reload();
    if (!usageProc.running)
      usageProc.running = true;
  }

  function refreshPerAppUsage(): void {
    if (perAppProc.running) {
      if (perAppDirty && usageHistoryLoaded) {
        perAppDirty = false;
        perAppLastSaveMs = Date.now();
        usageHistoryDailyPerApp = prunePerAppHistory(Object.assign({}, usageHistoryDailyPerApp || {}));
        saveUsageHistory();
      }
      return;
    }
    perAppStatusText = "";
    perAppLastByKey = ({});
    perAppProc.running = true;
  }

  function resetUsageBaseline(): void {
    const next = {};
    const keys = Object.keys(usageRawByIface || {});
    for (let i = 0; i < keys.length; i++) {
      const k = keys[i];
      next[k] = {
        rx: usageRawByIface[k].rx,
        tx: usageRawByIface[k].tx
      };
    }
    usageBaselineByIface = next;
    perAppSessionByName = ({});
    applyUsageTotals();
  }

  function clearUsageHistory(): void {
    usageHistoryDaily = ({});
    usageHistoryDailyPerApp = ({});
    usageHistoryLastByIface = Object.assign({}, usageRawByIface || {});
    perAppSessionByName = ({});
    perAppDirty = false;
    lastDataLimitAlertKey = "";
    saveUsageHistory();
    resetUsageBaseline();
  }

  Component.onCompleted: {
    refreshUsage();
    refreshPerAppUsage();
  }

  function applyUsageTotals(): void {
    const list = [];
    let sumRx = 0;
    let sumTx = 0;
    const keys = Object.keys(usageRawByIface || {});
    for (let i = 0; i < keys.length; i++) {
      const name = keys[i];
      const cur = usageRawByIface[name];
      const base = usageBaselineByIface[name];
      const rx = (base && cur.rx >= base.rx) ? (cur.rx - base.rx) : cur.rx;
      const tx = (base && cur.tx >= base.tx) ? (cur.tx - base.tx) : cur.tx;
      sumRx += rx;
      sumTx += tx;
      if (rx > 0 || tx > 0) {
        list.push({
          name: name,
          rxBytes: rx,
          txBytes: tx,
          totalBytes: rx + tx
        });
      }
    }
    list.sort((a, b) => b.totalBytes - a.totalBytes);
    totalRxBytes = sumRx;
    totalTxBytes = sumTx;
    usageInterfaces = list;
  }

  function parseUsage(raw: string): void {
    const lines = String(raw || "").split("\n");
    const nextRaw = {};
    for (let i = 0; i < lines.length; i++) {
      const parts = lines[i].trim().split("|");
      if (parts.length < 3)
        continue;
      const name = parts[0].trim();
      const rx = Number(parts[1]);
      const tx = Number(parts[2]);
      if (!name || !Number.isFinite(rx) || !Number.isFinite(tx))
        continue;
      nextRaw[name] = { rx: rx, tx: tx };
    }
    usageRawByIface = nextRaw;
    applyUsageTotals();
    if (usageHistoryLoaded)
      recordUsageToHistory(nextRaw);
  }

  Process {
    id: usageProc
    command: ["sh", "-c", "for d in /sys/class/net/*; do n=$(basename \"$d\"); [ \"$n\" = \"lo\" ] && continue; [ -r \"$d/statistics/rx_bytes\" ] || continue; rx=$(cat \"$d/statistics/rx_bytes\" 2>/dev/null || echo 0); tx=$(cat \"$d/statistics/tx_bytes\" 2>/dev/null || echo 0); printf '%s|%s|%s\\n' \"$n\" \"$rx\" \"$tx\"; done"]
    stdout: StdioCollector {
      onStreamFinished: root.parseUsage(text)
    }
  }

  Process {
    id: dataLimitNotifyProc
    running: false
  }

  Process {
    id: perAppProc
    command: ["sh", "-c", "command -v nethogs >/dev/null 2>&1 || { echo '__MISSING__'; exit 0; }; stdbuf -oL nethogs -t -v 2 -d 2 2>/dev/null || echo '__PERM__'"]
    stdout: SplitParser {
      onRead: data => root.handlePerAppLine(data)
    }
    onExited: {
      if (root.perAppDirty && root.usageHistoryLoaded) {
        root.perAppDirty = false;
        root.perAppLastSaveMs = Date.now();
        root.usageHistoryDailyPerApp = root.prunePerAppHistory(Object.assign({}, root.usageHistoryDailyPerApp || {}));
        root.saveUsageHistory();
      }
      if (!root.perAppAvailable && root.perAppStatusText.length === 0)
        root.perAppStatusText = "Per-app tracking requires cap_net_raw/cap_net_admin on nethogs";
    }
  }

  FileView {
    id: usageHistoryFile
    printErrors: false
    path: root.usageHistoryFileUrl
    onLoaded: root.loadUsageHistory()
    onLoadFailed: {
      if (!root.usageHistoryLoaded) {
        root.usageHistoryLoaded = true;
        if (Object.keys(root.usageRawByIface || {}).length > 0)
          root.recordUsageToHistory(root.usageRawByIface);
      }
    }
  }

  Connections {
    target: Directory
    function onReadyChanged() {
      if (Directory.hasValidFileViewPath(usageHistoryFile))
        usageHistoryFile.reload();
    }
  }

  Connections {
    target: DesktopEntries.applications
    function onValuesChanged() {
      root.rebuildDesktopAppMeta();
    }
  }
}
