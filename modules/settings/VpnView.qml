pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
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
  readonly property int gutterSpace: UserInterface.space(winW, winH, "gutter")
  readonly property int rowHeight: UserInterface.size(winW, winH, "displaySmall")
  readonly property int actionButtonSize: UserInterface.size(winW, winH, "titleLarge")
  readonly property int iconSize: UserInterface.size(winW, winH, "bodyMedium")
  readonly property int labelFontSize: UserInterface.size(winW, winH, "bodyCompact")

  property var vpnProfiles: []
  property bool loading: false
  property string busyName: ""
  property string errorName: ""
  property string errorText: ""
  property string credsTargetName: ""
  property string pendingConnectName: ""
  property string actionKind: ""

  function refresh(): void {
    if (profilesProc.running)
      return;
    loading = true;
    profilesProc.running = true;
  }

  function parseProfiles(raw: string): void {
    loading = false;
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

  function toggleProfile(name: string, isActive: bool): void {
    if (!name || actionProc.running)
      return;
    errorText = "";
    busyName = name;
    actionKind = isActive ? "down" : "up";
    if (!isActive)
      vpnConnectTimer.restart();
    actionProc.command = ["nmcli", "connection", isActive ? "down" : "up", "id", name];
    actionProc.running = true;
  }

  function saveCredentialsAndConnect(name: string, username: string, password: string): void {
    if (!name || !password || actionProc.running)
      return;
    const trimmedUser = username.trim();
    if (trimmedUser.length > 0) {
      const nextUsers = Object.assign({}, NetworkService.vpnUsernames || {});
      nextUsers[name] = trimmedUser;
      NetworkService.vpnUsernames = nextUsers;
    }
    errorText = "";
    busyName = name;
    pendingConnectName = name;
    actionKind = "creds";
    const cmd = ["nmcli", "connection", "modify", "id", name];
    if (trimmedUser.length > 0) {
      cmd.push("vpn.user-name");
      cmd.push(trimmedUser);
    }
    cmd.push("+vpn.data");
    cmd.push("password-flags=0");
    cmd.push("vpn.secrets");
    cmd.push("password=" + password);
    actionProc.command = cmd;
    actionProc.running = true;
  }

  function cancelConnecting(name: string): void {
    vpnConnectTimer.stop();
    if (actionProc.running)
      actionProc.running = false;
    actionKind = "";
    pendingConnectName = "";
    busyName = "";
    errorText = "";
    if (name) {
      cancelVpnProc.command = ["nmcli", "connection", "down", "id", name];
      cancelVpnProc.running = true;
    } else {
      refresh();
    }
  }

  function deleteProfile(name: string): void {
    if (!name || actionProc.running)
      return;
    errorText = "";
    if (credsTargetName === name)
      credsTargetName = "";
    if (NetworkService.vpnUsernames && NetworkService.vpnUsernames[name] !== undefined) {
      const nextUsers = Object.assign({}, NetworkService.vpnUsernames);
      delete nextUsers[name];
      NetworkService.vpnUsernames = nextUsers;
    }
    busyName = name;
    actionKind = "delete";
    actionProc.command = ["nmcli", "connection", "delete", "id", name];
    actionProc.running = true;
  }

  function importProfile(rawPath: string): void {
    const cleanPath = String(rawPath || "").replace(/^file:\/\//, "").trim();
    if (!cleanPath || actionProc.running)
      return;
    const baseName = cleanPath.split("/").pop().replace(/\.(ovpn|conf)$/i, "").trim();
    for (let i = 0; i < root.vpnProfiles.length; i++) {
      if (String(root.vpnProfiles[i].name || "").toLowerCase() === baseName.toLowerCase()) {
        errorName = "";
        errorText = "Profile \"" + baseName + "\" already exists";
        return;
      }
    }
    const lower = cleanPath.toLowerCase();
    const vpnType = lower.endsWith(".conf") ? "wireguard" : "openvpn";
    errorName = "";
    errorText = "";
    loading = true;
    actionKind = "import";
    actionProc.command = ["nmcli", "connection", "import", "type", vpnType, "file", cleanPath];
    actionProc.running = true;
  }

  function openImportPicker(): void {
    FilePickerService.open({
      title: "Import VPN Profile",
      nameFilters: ["*.ovpn", "*.conf"],
      onSelect: path => root.importProfile(path),
      onClose: () => SettingsService.closeOverlayView()
    });
    SettingsService.openOverlayView(Qt.resolvedUrl("../filepicker/FilePicker.qml"));
  }

  Component.onCompleted: refresh()

  Process {
    id: profilesProc
    command: ["nmcli", "-t", "-f", "NAME,TYPE,STATE", "connection", "show"]
    stdout: StdioCollector {
      onStreamFinished: root.parseProfiles(text)
    }
    onExited: exitCode => {
      if (exitCode !== 0)
        root.loading = false;
    }
  }

  Timer {
    id: vpnConnectTimer
    interval: 25000
    repeat: false
    onTriggered: {
      if (!actionProc.running || (root.actionKind !== "up" && root.actionKind !== "up_after_creds"))
        return;
      const timedOutName = root.busyName;
      actionProc.running = false;
      root.actionKind = "";
      root.pendingConnectName = "";
      root.busyName = "";
      root.errorName = timedOutName;
      root.errorText = "Connection timed out";
      if (timedOutName) {
        cancelVpnProc.command = ["nmcli", "connection", "down", "id", timedOutName];
        cancelVpnProc.running = true;
      } else {
        root.refresh();
      }
    }
  }

  Process {
    id: cancelVpnProc
    running: false
    onExited: root.refresh()
  }

  Process {
    id: actionProc
    property string errBuf: ""
    stderr: StdioCollector {
      onStreamFinished: actionProc.errBuf = String(text || "").trim()
    }
    onExited: exitCode => {
      vpnConnectTimer.stop();
      const err = actionProc.errBuf;
      const kind = root.actionKind;
      const target = root.pendingConnectName;
      const failedName = root.busyName;
      actionProc.errBuf = "";
      root.actionKind = "";

      if (kind === "creds" && exitCode === 0 && target.length > 0) {
        root.pendingConnectName = "";
        root.credsTargetName = "";
        root.actionKind = "up_after_creds";
        vpnConnectTimer.restart();
        actionProc.command = ["nmcli", "connection", "up", "id", target];
        actionProc.running = true;
        return;
      }

      root.pendingConnectName = "";
      if (exitCode !== 0) {
        const lowerErr = err.toLowerCase();
        const isAuthErr = lowerErr.indexOf("secret") !== -1 || lowerErr.indexOf("password") !== -1 || lowerErr.indexOf("agent") !== -1 || lowerErr.indexOf("auth") !== -1;
        if (kind === "up_after_creds" && failedName && isAuthErr) {
          root.credsTargetName = failedName;
          root.errorName = failedName;
          root.errorText = "Authentication failed — check username and password";
        } else if (kind === "up" && failedName && isAuthErr) {
          root.credsTargetName = failedName;
          root.errorName = failedName;
          root.errorText = "Enter username and password to connect";
        } else if (kind.length > 0) {
          root.errorName = kind === "import" ? "" : failedName;
          root.errorText = root.formatVpnError(err);
        }
      } else if (kind === "up" || kind === "up_after_creds") {
        root.credsTargetName = "";
        if (root.errorName === failedName) {
          root.errorName = "";
          root.errorText = "";
        }
      }
      root.busyName = "";
      root.refresh();
    }
  }

  ColumnLayout {
    anchors.fill: parent
    spacing: root.layoutSpace

    Header {
      winW: root.winW
      winH: root.winH
      title: "VPN"
      onBackClicked: root.backClicked()

      RowLayout {
        spacing: Math.max(2, root.gutterSpace)

        IconButton {
          Layout.preferredWidth: root.actionButtonSize
          Layout.preferredHeight: root.actionButtonSize
          winW: root.winW
          winH: root.winH
          icon: "add"
          buttonSize: root.actionButtonSize
          iconSize: UserInterface.size(root.winW, root.winH, "bodyLarge")
          topLeftRadius: UserInterface.baseRadius
          bottomLeftRadius: UserInterface.baseRadius
          topRightRadius: UserInterface.innerRadius
          bottomRightRadius: UserInterface.innerRadius
          interactive: root.busyName.length === 0
          opacity: root.busyName.length === 0 ? 1.0 : 0.45
          onClicked: root.openImportPicker()

          Behavior on opacity {
            EffectAnimation {}
          }
        }

        IconButton {
          Layout.preferredWidth: root.actionButtonSize
          Layout.preferredHeight: root.actionButtonSize
          winW: root.winW
          winH: root.winH
          icon: "refresh"
          buttonSize: root.actionButtonSize
          iconSize: UserInterface.size(root.winW, root.winH, "bodyLarge")
          topLeftRadius: UserInterface.innerRadius
          bottomLeftRadius: UserInterface.innerRadius
          topRightRadius: UserInterface.baseRadius
          bottomRightRadius: UserInterface.baseRadius
          loading: root.loading
          onClicked: root.refresh()
        }
      }
    }

    Flickable {
      id: vpnFlick
      Layout.fillWidth: true
      Layout.fillHeight: true
      contentWidth: width
      contentHeight: pageColumn.implicitHeight
      clip: true

      SmoothScroll {
        view: vpnFlick
      }

      ColumnLayout {
        id: pageColumn
        width: vpnFlick.width
        spacing: root.layoutSpace

        SettingsSection {
          winW: root.winW
          winH: root.winH
          icon: "vpn_key"
          title: "VPN Profiles"

          Text {
            visible: root.errorText.length > 0 && root.errorName.length === 0
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            text: root.errorText
            font.family: UserInterface.textFont
            font.pixelSize: UserInterface.size(root.winW, root.winH, "labelMedium")
            color: Theme.error
          }

          Text {
            visible: root.vpnProfiles.length === 0
            Layout.fillWidth: true
            Layout.preferredHeight: root.rowHeight
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: "No VPN profiles configured"
            font.family: UserInterface.textFont
            font.pixelSize: root.labelFontSize
            color: Theme.muted
          }

          AnimatedListView {
            id: vpnList
            visible: root.vpnProfiles.length > 0
            animationsEnabled: SettingsService.isOpen
            Layout.fillWidth: true
            Layout.preferredHeight: contentHeight
            interactive: false
            clip: false
            spacing: root.gutterSpace
            model: ScriptModel {
              values: root.vpnProfiles
              objectProp: "name"
            }

            delegate: Item {
              id: vpnItem
              required property var modelData
              readonly property string profileName: modelData.name || ""
              readonly property var liveProfile: {
                for (let i = 0; i < root.vpnProfiles.length; i++) {
                  if (root.vpnProfiles[i].name === vpnItem.profileName)
                    return root.vpnProfiles[i];
                }
                return modelData;
              }
              readonly property bool isActive: Boolean(vpnItem.liveProfile.active)
              readonly property bool isActivating: Boolean(vpnItem.liveProfile.activating)
              readonly property bool isBusy: root.busyName === vpnItem.profileName
              readonly property bool isOpenVpn: vpnItem.liveProfile.type === "vpn"
              readonly property string typeLabel: vpnItem.liveProfile.type === "wireguard" ? "WireGuard" : "VPN"
              readonly property bool isExpanded: vpnItem.isOpenVpn && root.credsTargetName === vpnItem.profileName && !vpnItem.isActive
              property real expandProgress: isExpanded ? 1.0 : 0.0

              onIsExpandedChanged: {
                if (isExpanded) {
                  vpnPassInput.clear();
                  Qt.callLater(() => {
                    if (vpnItem.isExpanded)
                      vpnUserInput.forceActiveFocus();
                  });
                } else {
                  vpnPassInput.inputItem.focus = false;
                  vpnUserInput.focus = false;
                }
              }

              readonly property real collapsedHeight: Math.round(root.rowHeight)
              readonly property real expandedHeight: Math.round(root.rowHeight + root.gutterSpace + vpnUserBox.height + root.gutterSpace + vpnPassInput.inputHeight)

              Behavior on expandProgress {
                enabled: vpnList.animationsReady && SettingsService.isOpen
                SpatialAnimation {
                  duration: Motion.durationShort
                }
              }

              width: vpnList.width
              implicitHeight: Math.round(collapsedHeight + (expandedHeight - collapsedHeight) * expandProgress)
              height: implicitHeight

              SettingsRow {
                id: vpnRow
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                height: root.rowHeight
                winW: root.winW
                winH: root.winH
                icon: vpnItem.isActive ? "vpn_lock" : "vpn_key"
                title: vpnItem.profileName
                readonly property bool hasError: root.errorText.length > 0 && root.errorName === vpnItem.profileName
                subtitle: {
                  if (vpnItem.isBusy)
                    return vpnItem.isActive ? "Disconnecting..." : "Connecting...";
                  if (vpnRow.hasError)
                    return root.errorText;
                  if (vpnItem.isActive)
                    return "Connected";
                  return vpnItem.typeLabel;
                }
                subtitleColor: vpnRow.hasError ? Theme.error : (vpnItem.isActive ? Theme.primary : Theme.muted)

                RowLayout {
                  spacing: Math.max(2, root.gutterSpace)

                  IconButton {
                    visible: vpnItem.isOpenVpn && !vpnItem.isActive
                    Layout.preferredWidth: root.actionButtonSize
                    Layout.preferredHeight: root.actionButtonSize
                    winW: root.winW
                    winH: root.winH
                    icon: "key"
                    buttonSize: root.actionButtonSize
                    iconSize: root.iconSize
                    topLeftRadius: UserInterface.baseRadius
                    bottomLeftRadius: UserInterface.baseRadius
                    topRightRadius: UserInterface.innerRadius
                    bottomRightRadius: UserInterface.innerRadius
                    backgroundColor: Theme.overlayBackdrop
                    inactiveHoverColor: Theme.subtleTint
                    interactive: root.busyName.length === 0
                    opacity: root.busyName.length > 0 ? 0.45 : 1.0
                    onClicked: {
                      root.errorText = "";
                      root.credsTargetName = vpnItem.isExpanded ? "" : vpnItem.profileName;
                    }

                    Behavior on opacity {
                      EffectAnimation {}
                    }
                  }

                  InteractiveSurface {
                    readonly property bool canCancel: vpnItem.isBusy && !vpnItem.isActive
                    Layout.preferredHeight: root.actionButtonSize
                    implicitWidth: vpnActionLabel.implicitWidth + root.sectionSpace * 4
                    topLeftRadius: (vpnItem.isOpenVpn && !vpnItem.isActive) ? UserInterface.innerRadius : UserInterface.baseRadius
                    bottomLeftRadius: (vpnItem.isOpenVpn && !vpnItem.isActive) ? UserInterface.innerRadius : UserInterface.baseRadius
                    topRightRadius: UserInterface.innerRadius
                    bottomRightRadius: UserInterface.innerRadius
                    color: Theme.overlayBackdrop
                    hoverColor: Theme.subtleTint
                    rippleColor: Theme.primary
                    pressedScale: 0.96
                    interactive: root.busyName.length === 0 || canCancel
                    opacity: (root.busyName.length > 0 && !vpnItem.isBusy) ? 0.45 : 1.0
                    onClicked: {
                      if (canCancel) {
                        root.cancelConnecting(vpnItem.profileName);
                      } else if (!vpnItem.isActive && vpnItem.isExpanded && vpnPassInput.text.length > 0) {
                        const pwd = vpnPassInput.text;
                        vpnPassInput.clear();
                        root.saveCredentialsAndConnect(vpnItem.profileName, vpnUserInput.text, pwd);
                      } else {
                        root.toggleProfile(vpnItem.profileName, vpnItem.isActive);
                      }
                    }

                    Behavior on opacity {
                      EffectAnimation {}
                    }

                    Text {
                      id: vpnActionLabel
                      anchors.centerIn: parent
                      text: (vpnItem.isBusy && !vpnItem.isActive) ? "Cancel" : (vpnItem.isActive ? "Disconnect" : "Connect")
                      font.family: UserInterface.textFont
                      font.pixelSize: UserInterface.size(root.winW, root.winH, "labelMedium")
                      font.weight: Font.DemiBold
                      color: Theme.text
                    }
                  }

                  ConfirmActions {
                    winW: root.winW
                    winH: root.winH
                    btnSize: root.actionButtonSize
                    iconPx: root.iconSize
                    confirmIconPx: root.iconSize
                    idleIcon: ""
                    idleText: "Delete"
                    idleHoverColor: Theme.subtleTint
                    idleTopLeftRadius: UserInterface.innerRadius
                    idleBottomLeftRadius: UserInterface.innerRadius
                    actionEnabled: !vpnItem.isBusy && root.busyName.length === 0
                    opacity: (!vpnItem.isBusy && root.busyName.length === 0) ? 1.0 : 0.45
                    onConfirmed: root.deleteProfile(vpnItem.profileName)

                    Behavior on opacity {
                      EffectAnimation {}
                    }
                  }
                }
              }

              Item {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: vpnRow.bottom
                anchors.topMargin: root.gutterSpace
                height: Math.max(0, vpnItem.height - vpnItem.collapsedHeight - root.gutterSpace)
                clip: true
                opacity: vpnItem.expandProgress
                visible: vpnItem.expandProgress > 0.01

                ColumnLayout {
                  anchors.left: parent.left
                  anchors.right: parent.right
                  anchors.top: parent.top
                  spacing: root.gutterSpace

                  Rectangle {
                    id: vpnUserBox
                    Layout.fillWidth: true
                    height: vpnPassInput.inputHeight
                    Layout.preferredHeight: vpnPassInput.inputHeight
                    radius: UserInterface.baseRadius
                    color: Theme.overlayBackdrop

                    RowLayout {
                      anchors {
                        fill: parent
                        leftMargin: root.sectionSpace
                        rightMargin: root.sectionSpace
                      }
                      spacing: root.sectionSpace

                      Text {
                        text: "person"
                        font.family: UserInterface.iconFont
                        font.pixelSize: UserInterface.size(root.winW, root.winH, "bodyMedium")
                        color: vpnUserInput.activeFocus ? Theme.primary : Theme.muted
                      }

                      TextInput {
                        id: vpnUserInput
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        verticalAlignment: TextInput.AlignVCenter
                        enabled: vpnItem.isExpanded && !vpnItem.isBusy
                        text: (NetworkService.vpnUsernames && NetworkService.vpnUsernames[vpnItem.profileName]) || ""
                        color: Theme.text
                        selectionColor: Theme.primary
                        selectedTextColor: Theme.background
                        font.family: UserInterface.textFont
                        font.pixelSize: UserInterface.size(root.winW, root.winH, "labelMedium")
                        clip: true
                        selectByMouse: true
                        onTextEdited: {
                          if (root.errorText.length > 0)
                            root.errorText = "";
                          const nextUsers = Object.assign({}, NetworkService.vpnUsernames || {});
                          nextUsers[vpnItem.profileName] = text;
                          NetworkService.vpnUsernames = nextUsers;
                        }
                        onAccepted: vpnPassInput.focusInput()

                        Text {
                          anchors.fill: parent
                          verticalAlignment: Text.AlignVCenter
                          visible: vpnUserInput.text.length === 0
                          text: "Username"
                          font.family: UserInterface.textFont
                          font.pixelSize: UserInterface.size(root.winW, root.winH, "labelMedium")
                          color: Theme.muted
                        }
                      }
                    }
                  }

                  PasswordInput {
                    id: vpnPassInput
                    Layout.fillWidth: true
                    height: vpnPassInput.inputHeight
                    winW: root.winW
                    winH: root.winH
                    enabled: vpnItem.isExpanded && !vpnItem.isBusy
                    surfaceColor: Theme.overlayBackdrop
                    eyeHoverColor: Theme.subtleTint
                    fontSize: UserInterface.size(root.winW, root.winH, "labelMedium")
                    placeholderText: "Password"
                    requireNonEmpty: true
                    loading: vpnItem.isBusy
                    onTextEdited: {
                      if (root.errorText.length > 0)
                        root.errorText = "";
                    }
                    onSubmitted: value => {
                      root.saveCredentialsAndConnect(vpnItem.profileName, vpnUserInput.text, value);
                      vpnPassInput.clear();
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  }
}
