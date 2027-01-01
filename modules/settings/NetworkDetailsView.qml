pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import qs.configs
import qs.services
import qs.components

Item {
  id: root

  property real winW: 0
  property real winH: 0

  signal backClicked

  readonly property int layoutSpace: UserInterface.space(winW, winH, "layout")
  readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property int rowHeight: UserInterface.size(winW, winH, "displaySmall")
  readonly property int inputHeight: UserInterface.size(winW, winH, "titleLarge")
  readonly property int inputFontSize: UserInterface.size(winW, winH, "labelMedium")
  readonly property int inputWidth: Math.round(UserInterface.size(winW, winH, "displayMega") * 2.6)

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

  readonly property var ipv4MethodOptions: [
    { value: "auto", label: "Auto" },
    { value: "manual", label: "Manual" }
  ]

  readonly property var ipv6MethodOptions: [
    { value: "auto", label: "Auto" },
    { value: "manual", label: "Manual" },
    { value: "disabled", label: "Off" }
  ]

  readonly property var meteredOptions: [
    { value: "unknown", label: "Auto" },
    { value: "yes", label: "Yes" },
    { value: "no", label: "No" }
  ]

  readonly property var macModeOptions: [
    { value: "preserve", label: "Preserve" },
    { value: "permanent", label: "Permanent" },
    { value: "stable", label: "Stable" },
    { value: "random", label: "Random" }
  ]

  readonly property string macPropKey: ifaceType === "Ethernet" ? "802-3-ethernet.cloned-mac-address" : "802-11-wireless.cloned-mac-address"
  readonly property string macBindPropKey: ifaceType === "Ethernet" ? "802-3-ethernet.mac-address" : "802-11-wireless.mac-address"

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

  readonly property string targetSsid: NetworkService.detailsTargetSsid
  readonly property bool isTargetOther: targetSsid.length > 0 && targetSsid !== NetworkService.ssid

  function refresh(): void {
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

  Component.onCompleted: refresh()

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

  ColumnLayout {
    anchors.fill: parent
    spacing: root.layoutSpace

    Header {
      winW: root.winW
      winH: root.winH
      title: root.isTargetOther ? root.targetSsid : "Network Details"
      onBackClicked: root.backClicked()
    }

    Flickable {
      id: detailsFlick
      Layout.fillWidth: true
      Layout.fillHeight: true
      contentWidth: width
      contentHeight: pageColumn.implicitHeight
      clip: true

      SmoothScroll {
        view: detailsFlick
      }

      ColumnLayout {
        id: pageColumn
        width: detailsFlick.width
        spacing: root.layoutSpace

        SettingsSection {
          visible: root.connectionName.length > 0
          winW: root.winW
          winH: root.winH
          icon: "tune"
          title: "Options"

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "autorenew"
            title: "Auto-Connect"
            subtitle: "Connect automatically when in range"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: root.autoConnect
              onToggled: nextVal => root.setAutoConnect(nextVal)
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "data_usage"
            title: "Metered Connection"
            subtitle: "Limit background data usage on this network"

            SegmentedControl {
              winW: root.winW
              winH: root.winH
              segmentColor: Theme.overlayBackdrop
              hoverColor: Theme.subtleTint
              options: root.meteredOptions
              value: root.meteredMode
              onSelected: nextVal => root.setMeteredMode(nextVal)
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "shield"
            title: "MAC Address"
            subtitle: {
              if (root.macMode === "permanent")
                return "Hardware MAC (best for MAC filtering) · applies on reconnect";
              if (/^([0-9a-f]{2}:){5}[0-9a-f]{2}$/.test(root.macMode))
                return "Custom: " + root.macMode.toUpperCase() + " · applies on reconnect";
              return "Applies on next reconnect";
            }

            SegmentedControl {
              winW: root.winW
              winH: root.winH
              segmentColor: Theme.overlayBackdrop
              hoverColor: Theme.subtleTint
              options: root.macModeOptions
              value: root.macMode
              onSelected: nextVal => root.setMacMode(nextVal)
            }
          }

          SettingsRow {
            visible: root.availableMacOptions.length > 1
            winW: root.winW
            winH: root.winH
            icon: "devices"
            title: "Device MAC"
            subtitle: "Bind this profile to a specific interface"

            Selector {
              winW: root.winW
              winH: root.winH
              options: root.availableMacOptions
              value: root.boundMacAddress
              onChanged: nextVal => root.setBoundMacAddress(nextVal)
            }
          }
        }

        SettingsSection {
          visible: root.connectionName.length > 0
          winW: root.winW
          winH: root.winH
          icon: "dns"
          title: "IPv4 & DNS"

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "settings_ethernet"
            title: "IPv4 Method"
            subtitle: "Applies on next reconnect"

            SegmentedControl {
              winW: root.winW
              winH: root.winH
              segmentColor: Theme.overlayBackdrop
              hoverColor: Theme.subtleTint
              options: root.ipv4MethodOptions
              value: root.ipv4Method
              onSelected: nextVal => root.setIpv4Method(nextVal)
            }
          }

          Item {
            id: staticIpWrap
            readonly property bool shown: root.ipv4Method === "manual"
            Layout.fillWidth: true
            Layout.preferredHeight: shown ? (root.rowHeight * 2 + root.sectionSpace) : 0
            clip: true
            opacity: shown ? 1.0 : 0.0
            visible: opacity > 0.01

            Behavior on Layout.preferredHeight {
              SpatialAnimation {}
            }
            Behavior on opacity {
              EffectAnimation {}
            }

            ColumnLayout {
              anchors.left: parent.left
              anchors.right: parent.right
              anchors.top: parent.top
              spacing: root.sectionSpace

              SettingsRow {
                height: root.rowHeight
                winW: root.winW
                winH: root.winH
                icon: "lan"
                title: "Static IPv4"
                subtitle: "CIDR format, e.g. 192.168.1.50/24"

                Rectangle {
                  Layout.preferredWidth: root.inputWidth
                  Layout.preferredHeight: root.inputHeight
                  radius: UserInterface.baseRadius
                  color: Theme.overlayBackdrop

                  TextInput {
                    id: addrInput
                    anchors {
                      fill: parent
                      leftMargin: root.sectionSpace
                      rightMargin: root.sectionSpace
                    }
                    verticalAlignment: TextInput.AlignVCenter
                    text: root.ipv4CustomAddress
                    color: Theme.text
                    selectionColor: Theme.primary
                    selectedTextColor: Theme.background
                    font.family: UserInterface.textFont
                    font.pixelSize: root.inputFontSize
                    clip: true
                    selectByMouse: true
                    onEditingFinished: root.saveIpv4Address(text)

                    Text {
                      anchors.fill: parent
                      verticalAlignment: Text.AlignVCenter
                      visible: addrInput.text.length === 0
                      text: "192.168.1.50/24"
                      font.family: UserInterface.textFont
                      font.pixelSize: root.inputFontSize
                      color: Theme.muted
                    }
                  }
                }
              }

              SettingsRow {
                height: root.rowHeight
                winW: root.winW
                winH: root.winH
                icon: "alt_route"
                title: "Gateway"
                subtitle: "Router address, e.g. 192.168.1.1"

                Rectangle {
                  Layout.preferredWidth: root.inputWidth
                  Layout.preferredHeight: root.inputHeight
                  radius: UserInterface.baseRadius
                  color: Theme.overlayBackdrop

                  TextInput {
                    id: gwInput
                    anchors {
                      fill: parent
                      leftMargin: root.sectionSpace
                      rightMargin: root.sectionSpace
                    }
                    verticalAlignment: TextInput.AlignVCenter
                    text: root.ipv4CustomGateway
                    color: Theme.text
                    selectionColor: Theme.primary
                    selectedTextColor: Theme.background
                    font.family: UserInterface.textFont
                    font.pixelSize: root.inputFontSize
                    clip: true
                    selectByMouse: true
                    onEditingFinished: root.saveIpv4Gateway(text)

                    Text {
                      anchors.fill: parent
                      verticalAlignment: Text.AlignVCenter
                      visible: gwInput.text.length === 0
                      text: "192.168.1.1"
                      font.family: UserInterface.textFont
                      font.pixelSize: root.inputFontSize
                      color: Theme.muted
                    }
                  }
                }
              }
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "dns"
            title: "Custom DNS"
            subtitle: "Leave blank for automatic DNS"

            Rectangle {
              Layout.preferredWidth: root.inputWidth
              Layout.preferredHeight: root.inputHeight
              radius: UserInterface.baseRadius
              color: Theme.overlayBackdrop

              TextInput {
                id: dnsInput
                anchors {
                  fill: parent
                  leftMargin: root.sectionSpace
                  rightMargin: root.sectionSpace
                }
                verticalAlignment: TextInput.AlignVCenter
                text: root.ipv4CustomDns
                color: Theme.text
                selectionColor: Theme.primary
                selectedTextColor: Theme.background
                font.family: UserInterface.textFont
                font.pixelSize: root.inputFontSize
                clip: true
                selectByMouse: true
                onEditingFinished: root.saveIpv4Dns(text)

                Text {
                  anchors.fill: parent
                  verticalAlignment: Text.AlignVCenter
                  visible: dnsInput.text.length === 0
                  text: "1.1.1.1, 8.8.8.8"
                  font.family: UserInterface.textFont
                  font.pixelSize: root.inputFontSize
                  color: Theme.muted
                }
              }
            }
          }
        }

        SettingsSection {
          visible: root.connectionName.length > 0
          winW: root.winW
          winH: root.winH
          icon: "public"
          title: "IPv6 & DNS"

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "settings_ethernet"
            title: "IPv6 Method"
            subtitle: "Applies on next reconnect"

            SegmentedControl {
              winW: root.winW
              winH: root.winH
              segmentColor: Theme.overlayBackdrop
              hoverColor: Theme.subtleTint
              options: root.ipv6MethodOptions
              value: root.ipv6Method
              onSelected: nextVal => root.setIpv6Method(nextVal)
            }
          }

          Item {
            id: staticIpv6Wrap
            readonly property bool shown: root.ipv6Method === "manual"
            Layout.fillWidth: true
            Layout.preferredHeight: shown ? (root.rowHeight * 2 + root.sectionSpace) : 0
            clip: true
            opacity: shown ? 1.0 : 0.0
            visible: opacity > 0.01

            Behavior on Layout.preferredHeight {
              SpatialAnimation {}
            }
            Behavior on opacity {
              EffectAnimation {}
            }

            ColumnLayout {
              anchors.left: parent.left
              anchors.right: parent.right
              anchors.top: parent.top
              spacing: root.sectionSpace

              SettingsRow {
                height: root.rowHeight
                winW: root.winW
                winH: root.winH
                icon: "lan"
                title: "Static IPv6"
                subtitle: "CIDR format, e.g. 2001:db8::10/64"

                Rectangle {
                  Layout.preferredWidth: root.inputWidth
                  Layout.preferredHeight: root.inputHeight
                  radius: UserInterface.baseRadius
                  color: Theme.overlayBackdrop

                  TextInput {
                    id: addr6Input
                    anchors {
                      fill: parent
                      leftMargin: root.sectionSpace
                      rightMargin: root.sectionSpace
                    }
                    verticalAlignment: TextInput.AlignVCenter
                    text: root.ipv6CustomAddress
                    color: Theme.text
                    selectionColor: Theme.primary
                    selectedTextColor: Theme.background
                    font.family: UserInterface.textFont
                    font.pixelSize: root.inputFontSize
                    clip: true
                    selectByMouse: true
                    onEditingFinished: root.saveIpv6Address(text)

                    Text {
                      anchors.fill: parent
                      verticalAlignment: Text.AlignVCenter
                      visible: addr6Input.text.length === 0
                      text: "2001:db8::10/64"
                      font.family: UserInterface.textFont
                      font.pixelSize: root.inputFontSize
                      color: Theme.muted
                    }
                  }
                }
              }

              SettingsRow {
                height: root.rowHeight
                winW: root.winW
                winH: root.winH
                icon: "alt_route"
                title: "Gateway"
                subtitle: "Router IPv6 address"

                Rectangle {
                  Layout.preferredWidth: root.inputWidth
                  Layout.preferredHeight: root.inputHeight
                  radius: UserInterface.baseRadius
                  color: Theme.overlayBackdrop

                  TextInput {
                    id: gw6Input
                    anchors {
                      fill: parent
                      leftMargin: root.sectionSpace
                      rightMargin: root.sectionSpace
                    }
                    verticalAlignment: TextInput.AlignVCenter
                    text: root.ipv6CustomGateway
                    color: Theme.text
                    selectionColor: Theme.primary
                    selectedTextColor: Theme.background
                    font.family: UserInterface.textFont
                    font.pixelSize: root.inputFontSize
                    clip: true
                    selectByMouse: true
                    onEditingFinished: root.saveIpv6Gateway(text)

                    Text {
                      anchors.fill: parent
                      verticalAlignment: Text.AlignVCenter
                      visible: gw6Input.text.length === 0
                      text: "2001:db8::1"
                      font.family: UserInterface.textFont
                      font.pixelSize: root.inputFontSize
                      color: Theme.muted
                    }
                  }
                }
              }
            }
          }

          SettingsRow {
            visible: root.ipv6Method !== "disabled"
            winW: root.winW
            winH: root.winH
            icon: "dns"
            title: "Custom IPv6 DNS"
            subtitle: "Leave blank for automatic DNS"

            Rectangle {
              Layout.preferredWidth: root.inputWidth
              Layout.preferredHeight: root.inputHeight
              radius: UserInterface.baseRadius
              color: Theme.overlayBackdrop

              TextInput {
                id: dns6Input
                anchors {
                  fill: parent
                  leftMargin: root.sectionSpace
                  rightMargin: root.sectionSpace
                }
                verticalAlignment: TextInput.AlignVCenter
                text: root.ipv6CustomDns
                color: Theme.text
                selectionColor: Theme.primary
                selectedTextColor: Theme.background
                font.family: UserInterface.textFont
                font.pixelSize: root.inputFontSize
                clip: true
                selectByMouse: true
                onEditingFinished: root.saveIpv6Dns(text)

                Text {
                  anchors.fill: parent
                  verticalAlignment: Text.AlignVCenter
                  visible: dns6Input.text.length === 0
                  text: "2606:4700:4700::1111"
                  font.family: UserInterface.textFont
                  font.pixelSize: root.inputFontSize
                  color: Theme.muted
                }
              }
            }
          }
        }

        SettingsSection {
          visible: root.ifaceName.length > 0
          winW: root.winW
          winH: root.winH
          icon: NetworkService.iconName
          title: "Connection"

          SettingsRow {
            visible: root.connectionName.length > 0
            winW: root.winW
            winH: root.winH
            icon: NetworkService.iconName
            title: "Network"
            subtitle: root.connectionName
          }

          SettingsRow {
            visible: root.ifaceType.length > 0
            winW: root.winW
            winH: root.winH
            icon: "info"
            title: "Type"
            subtitle: root.ifaceType + (root.ifaceName ? (" (" + root.ifaceName + ")") : "")
          }

          SettingsRow {
            visible: root.signalText.length > 0
            winW: root.winW
            winH: root.winH
            icon: "network_wifi"
            title: "Signal Strength"
            subtitle: root.signalText
          }

          SettingsRow {
            visible: root.linkSpeed.length > 0
            winW: root.winW
            winH: root.winH
            icon: "speed"
            title: "Link Speed"
            subtitle: root.linkSpeed
          }

          SettingsRow {
            visible: root.securityText.length > 0
            winW: root.winW
            winH: root.winH
            icon: "lock"
            title: "Security"
            subtitle: root.securityText
          }
        }

        SettingsSection {
          visible: root.ipv4Address.length > 0 || root.ipv4Gateway.length > 0 || root.ipv4Dns.length > 0 || root.ipv6Address.length > 0 || root.macAddress.length > 0
          winW: root.winW
          winH: root.winH
          icon: "router"
          title: "Addressing"

          SettingsRow {
            visible: root.ipv4Address.length > 0
            winW: root.winW
            winH: root.winH
            icon: "lan"
            title: "IPv4 Address"
            subtitle: root.ipv4Address
          }

          SettingsRow {
            visible: root.ipv4Gateway.length > 0
            winW: root.winW
            winH: root.winH
            icon: "alt_route"
            title: "Default Gateway"
            subtitle: root.ipv4Gateway
          }

          SettingsRow {
            visible: root.ipv4Dns.length > 0
            winW: root.winW
            winH: root.winH
            icon: "dns"
            title: "DNS"
            subtitle: root.ipv4Dns
          }

          SettingsRow {
            visible: root.ipv6Address.length > 0
            winW: root.winW
            winH: root.winH
            icon: "public"
            title: "IPv6 Address"
            subtitle: root.ipv6Address
          }

          SettingsRow {
            visible: root.macAddress.length > 0
            winW: root.winW
            winH: root.winH
            icon: "memory"
            title: "Hardware Address"
            subtitle: root.macAddress
          }
        }
      }
    }
  }
}
