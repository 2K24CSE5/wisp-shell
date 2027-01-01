pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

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
}
