pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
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
  readonly property int actionIconSize: UserInterface.size(winW, winH, "bodyLarge")
  readonly property int iconSize: UserInterface.size(winW, winH, "bodyMedium")
  readonly property int labelFontSize: UserInterface.size(winW, winH, "bodyCompact")
  readonly property int subLabelFontSize: UserInterface.size(winW, winH, "labelMedium")

  readonly property var vpnProfiles: NetworkSettingsService.vpnProfiles
  readonly property bool loading: NetworkSettingsService.vpnLoading
  readonly property string busyName: NetworkSettingsService.vpnBusyName
  readonly property string errorName: NetworkSettingsService.vpnErrorName
  readonly property string errorText: NetworkSettingsService.vpnErrorText
  readonly property string credsTargetName: NetworkSettingsService.vpnCredsTargetName

  function refresh(): void { NetworkSettingsService.refreshVpnProfiles(); }
  function toggleProfile(name: string, isActive: bool): void { NetworkSettingsService.toggleVpnProfile(name, isActive); }
  function saveCredentialsAndConnect(name: string, username: string, password: string): void { NetworkSettingsService.saveVpnCredentialsAndConnect(name, username, password); }
  function cancelConnecting(name: string): void { NetworkSettingsService.cancelVpnConnecting(name); }
  function deleteProfile(name: string): void { NetworkSettingsService.deleteVpnProfile(name); }
  function importProfile(rawPath: string): void { NetworkSettingsService.importVpnProfile(rawPath); }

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
          iconSize: root.actionIconSize
          backgroundColor: Theme.surfaceBackdrop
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
          iconSize: root.actionIconSize
          backgroundColor: Theme.surfaceBackdrop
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
            font.pixelSize: root.subLabelFontSize
            color: Theme.error
          }

          EmptyState {
            visible: root.vpnProfiles.length === 0
            Layout.fillWidth: true
            winW: root.winW
            winH: root.winH
            icon: "vpn_key_off"
            title: "No VPN profiles configured"
            titleSize: root.labelFontSize
            titleColor: Theme.muted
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
              readonly property bool isExpanded: vpnItem.isOpenVpn && NetworkSettingsService.vpnCredsTargetName === vpnItem.profileName && !vpnItem.isActive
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
                      NetworkSettingsService.vpnErrorText = "";
                      NetworkSettingsService.vpnCredsTargetName = vpnItem.isExpanded ? "" : vpnItem.profileName;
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
                      font.pixelSize: root.subLabelFontSize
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
                        font.pixelSize: root.iconSize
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
                        font.pixelSize: root.subLabelFontSize
                        clip: true
                        selectByMouse: true
                        onTextEdited: {
                          if (root.errorText.length > 0)
                            NetworkSettingsService.vpnErrorText = "";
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
                          font.pixelSize: root.subLabelFontSize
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
                    fontSize: root.subLabelFontSize
                    placeholderText: "Password"
                    requireNonEmpty: true
                    loading: vpnItem.isBusy
                    onTextEdited: {
                      if (root.errorText.length > 0)
                        NetworkSettingsService.vpnErrorText = "";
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
