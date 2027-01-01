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
  property string expandedSsid: ""

  readonly property int layoutSpace: UserInterface.space(winW, winH, "layout")
  readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property int gutterSpace: UserInterface.space(winW, winH, "gutter")
  readonly property int iconSize: UserInterface.size(winW, winH, "bodyLarge")
  readonly property int actionIconSize: UserInterface.size(winW, winH, "bodyMedium")
  readonly property int actionButtonSize: UserInterface.size(winW, winH, "titleLarge")
  readonly property int rowHeight: UserInterface.size(winW, winH, "displaySmall")
  readonly property int labelFontSize: UserInterface.size(winW, winH, "bodyCompact")
  readonly property int subLabelFontSize: UserInterface.size(winW, winH, "labelMedium")

  Component.onCompleted: NetworkService.startScan()
  Component.onDestruction: NetworkService.stopScan()

  Connections {
    target: SettingsService
    function onTabSubViewsChanged() {
      if (!SettingsService.tabSubView("network") && viewStack.showingSubView)
        viewStack.pop();
    }
    function onIsOpenChanged() {
      if (!SettingsService.isOpen) {
        root.expandedSsid = "";
        NetworkService.clearConnectError();
      }
    }
  }

  Connections {
    target: NetworkService
    function onWifiEnabledChanged() {
      if (!NetworkService.wifiEnabled) {
        root.expandedSsid = "";
        NetworkService.clearConnectError();
      }
    }
  }

  ViewStack {
    id: viewStack
    anchors.fill: parent
    winW: root.winW
    winH: root.winH

    Component.onCompleted: {
      const saved = SettingsService.tabSubView("network");
      if (saved.length > 0)
        push(saved);
    }

    onActiveSubViewChanged: {
      SettingsService.setTabSubView("network", activeSubView ? subViewSource : "");
    }

    ColumnLayout {
      anchors.fill: parent
      spacing: root.layoutSpace

    Flickable {
      id: networkFlick
      Layout.fillWidth: true
      Layout.fillHeight: true
      contentWidth: width
      contentHeight: sectionsColumn.implicitHeight
      clip: true

      SmoothScroll {
        view: networkFlick
      }

      ColumnLayout {
        id: sectionsColumn
        width: networkFlick.width
        spacing: root.layoutSpace

        SettingsSection {
          Layout.fillWidth: true
          winW: root.winW
          winH: root.winH
          icon: NetworkService.iconName
          title: "Network"

          SettingsRow {
            visible: NetworkService.wiredDevice !== null
            winW: root.winW
            winH: root.winH
            icon: "settings_ethernet"
            title: "Ethernet"
            subtitle: NetworkService.isEthernet ? "Connected via wired interface" : "Disconnected"
            subtitleColor: NetworkService.isEthernet ? Theme.primary : Theme.muted

            IconButton {
              visible: NetworkService.isEthernet
              Layout.preferredWidth: root.actionButtonSize
              Layout.preferredHeight: root.actionButtonSize
              winW: root.winW
              winH: root.winH
              icon: "tune"
              buttonSize: root.actionButtonSize
              iconSize: root.actionIconSize
              backgroundColor: Theme.overlayBackdrop
              inactiveHoverColor: Theme.subtleTint
              onClicked: {
                NetworkService.detailsTargetSsid = "";
                viewStack.push(Qt.resolvedUrl("NetworkDetailsView.qml"));
              }
            }
          }

          ExpandableSection {
            expanded: NetworkService.vpnConnected
            targetHeight: root.rowHeight

            SettingsRow {
              Layout.preferredHeight: root.rowHeight
              winW: root.winW
              winH: root.winH
              icon: "vpn_lock"
              title: "VPN"
              subtitle: "Connected"
              subtitleColor: Theme.primary
            }
          }

          SettingsRow {
            visible: NetworkService.wifiDevice !== null
            winW: root.winW
            winH: root.winH
            icon: "wifi"
            title: "Wi-Fi"
            subtitle: "Enable or disable the wireless adapter"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: NetworkService.wifiEnabled
              onToggled: NetworkService.toggleWifi()
            }
          }
        }

        ExpandableSection {
          expanded: NetworkService.wifiEnabled && NetworkService.wifiDevice !== null

          SettingsSection {
            id: networksSection
            winW: root.winW
            winH: root.winH
            icon: "wifi"
            title: "Available Networks"
          headerAction: IconButton {
            width: root.actionButtonSize
            height: root.actionButtonSize
            winW: root.winW
            winH: root.winH
            icon: "refresh"
            buttonSize: root.actionButtonSize
            iconSize: root.iconSize
            loading: NetworkService.scanning
            onClicked: NetworkService.scanning ? NetworkService.stopScan() : NetworkService.rescanWifi()
          }

          Text {
            visible: NetworkService.wifiNetworks.length === 0
            Layout.fillWidth: true
            Layout.preferredHeight: root.rowHeight
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: NetworkService.scanning ? "Scanning for networks..." : "No networks found"
            font.family: UserInterface.textFont
            font.pixelSize: root.labelFontSize
            color: Theme.muted
          }

          AnimatedListView {
            id: wifiList
            visible: NetworkService.wifiNetworks.length > 0
            animationsEnabled: SettingsService.isOpen && NetworkService.wifiEnabled
            Layout.fillWidth: true
            Layout.preferredHeight: contentHeight
            interactive: false
            clip: false
            spacing: root.gutterSpace
            model: ScriptModel {
              values: NetworkService.wifiNetworks
              objectProp: "ssid"
            }

            delegate: Item {
              id: netItem
              required property var modelData
              readonly property string ssid: modelData.ssid || ""
              readonly property var liveNet: {
                const list = NetworkService.wifiNetworks;
                for (let i = 0; i < list.length; i++) {
                  if (list[i].ssid === netItem.ssid)
                    return list[i];
                }
                return modelData;
              }
              readonly property bool inUse: Boolean(netItem.liveNet.inUse)
              readonly property bool known: Boolean(netItem.liveNet.known)
              readonly property bool secure: Boolean(netItem.liveNet.secure)
              readonly property bool isConnecting: netItem.ssid === NetworkService.connectingSsid
              readonly property bool hasError: netItem.ssid === NetworkService.errorSsid && NetworkService.connectError.length > 0
              readonly property bool isExpanded: (root.expandedSsid === netItem.ssid || (netItem.hasError && netItem.secure)) && !netItem.inUse
              property real expandProgress: isExpanded ? 1.0 : 0.0

              onIsExpandedChanged: {
                if (isExpanded) {
                  passwordInput.clear();
                  Qt.callLater(() => {
                    if (netItem.isExpanded)
                      passwordInput.focusInput();
                  });
                } else {
                  passwordInput.inputItem.focus = false;
                }
              }

              readonly property real collapsedHeight: Math.round(root.rowHeight)
              readonly property real expandedHeight: Math.round(root.rowHeight + root.gutterSpace + passwordInput.inputHeight)

              Behavior on expandProgress {
                enabled: wifiList.animationsReady && SettingsService.isOpen
                SpatialAnimation {
                  duration: Motion.durationShort
                }
              }

              width: wifiList.width
              implicitHeight: Math.round(collapsedHeight + (expandedHeight - collapsedHeight) * expandProgress)
              height: implicitHeight

              SettingsRow {
                id: rowWrap
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                height: root.rowHeight
                winW: root.winW
                winH: root.winH
                icon: netItem.inUse ? "wifi" : (netItem.secure ? "lock" : "wifi")
                title: netItem.ssid
                subtitle: {
                  if (netItem.isConnecting)
                    return "Connecting...";
                  if (netItem.inUse)
                    return "Connected";
                  if (netItem.known)
                    return "Saved";
                  return netItem.secure ? "Secured" : "Open";
                }
                subtitleColor: netItem.inUse ? Theme.primary : Theme.muted

                RowLayout {
                  spacing: Math.max(2, root.gutterSpace)

                  IconButton {
                    visible: netItem.known
                    Layout.preferredWidth: root.actionButtonSize
                    Layout.preferredHeight: root.actionButtonSize
                    winW: root.winW
                    winH: root.winH
                    icon: "tune"
                    buttonSize: root.actionButtonSize
                    iconSize: root.actionIconSize
                    topLeftRadius: UserInterface.baseRadius
                    bottomLeftRadius: UserInterface.baseRadius
                    topRightRadius: UserInterface.innerRadius
                    bottomRightRadius: UserInterface.innerRadius
                    backgroundColor: Theme.overlayBackdrop
                    inactiveHoverColor: Theme.subtleTint
                    interactive: NetworkService.connectingSsid.length === 0
                    opacity: NetworkService.connectingSsid.length > 0 ? 0.45 : 1.0
                    onClicked: {
                      NetworkService.detailsTargetSsid = netItem.inUse ? "" : netItem.ssid;
                      viewStack.push(Qt.resolvedUrl("NetworkDetailsView.qml"));
                    }

                    Behavior on opacity {
                      EffectAnimation {}
                    }
                  }

                  InteractiveSurface {
                    readonly property bool otherConnecting: NetworkService.connectingSsid.length > 0 && !netItem.isConnecting
                    visible: !netItem.inUse
                    interactive: !otherConnecting
                    opacity: otherConnecting ? 0.45 : 1.0
                    Layout.preferredHeight: root.actionButtonSize
                    implicitWidth: connectRow.implicitWidth + root.sectionSpace * 4
                    topLeftRadius: netItem.known ? UserInterface.innerRadius : UserInterface.baseRadius
                    bottomLeftRadius: netItem.known ? UserInterface.innerRadius : UserInterface.baseRadius
                    topRightRadius: netItem.known ? UserInterface.innerRadius : UserInterface.baseRadius
                    bottomRightRadius: netItem.known ? UserInterface.innerRadius : UserInterface.baseRadius
                    color: Theme.overlayBackdrop
                    hoverColor: Theme.subtleTint
                    rippleColor: Theme.primary
                    pressedScale: 0.96

                    Behavior on opacity {
                      EffectAnimation {}
                    }
                    onClicked: {
                      if (netItem.isConnecting) {
                        root.expandedSsid = "";
                        NetworkService.cancelConnectingWifi(netItem.ssid);
                        return;
                      }
                      const needsPassword = netItem.secure && (!netItem.known || netItem.hasError);
                      if (needsPassword) {
                        if (netItem.isExpanded) {
                          NetworkService.clearConnectError();
                          root.expandedSsid = "";
                        } else {
                          if (NetworkService.errorSsid !== netItem.ssid)
                            NetworkService.clearConnectError();
                          root.expandedSsid = netItem.ssid;
                        }
                      } else {
                        NetworkService.clearConnectError();
                        root.expandedSsid = "";
                        NetworkService.connectWifi(netItem.ssid, "");
                      }
                    }

                    RowLayout {
                      id: connectRow
                      anchors.centerIn: parent
                      spacing: 0

                      Text {
                        text: (netItem.isConnecting || netItem.isExpanded) ? "Cancel" : "Connect"
                        font.family: UserInterface.textFont
                        font.pixelSize: root.subLabelFontSize
                        font.weight: Font.DemiBold
                        color: Theme.text
                      }
                    }
                  }

                  InteractiveSurface {
                    visible: netItem.inUse
                    Layout.preferredHeight: root.actionButtonSize
                    implicitWidth: disconnectRow.implicitWidth + root.sectionSpace * 4
                    topLeftRadius: netItem.known ? UserInterface.innerRadius : UserInterface.baseRadius
                    bottomLeftRadius: netItem.known ? UserInterface.innerRadius : UserInterface.baseRadius
                    topRightRadius: netItem.known ? UserInterface.innerRadius : UserInterface.baseRadius
                    bottomRightRadius: netItem.known ? UserInterface.innerRadius : UserInterface.baseRadius
                    color: Theme.overlayBackdrop
                    hoverColor: Theme.subtleTint
                    rippleColor: Theme.primary
                    pressedScale: 0.96
                    onClicked: NetworkService.disconnectWifi(netItem.ssid)

                    RowLayout {
                      id: disconnectRow
                      anchors.centerIn: parent
                      spacing: 0

                      Text {
                        text: "Disconnect"
                        font.family: UserInterface.textFont
                        font.pixelSize: root.subLabelFontSize
                        font.weight: Font.DemiBold
                        color: Theme.text
                      }
                    }
                  }

                  ConfirmActions {
                    visible: netItem.known
                    actionEnabled: !netItem.isConnecting
                    opacity: netItem.isConnecting ? 0.45 : 1.0
                    winW: root.winW
                    winH: root.winH
                    btnSize: root.actionButtonSize
                    iconPx: root.actionIconSize
                    confirmIconPx: root.actionIconSize
                    idleIcon: ""
                    idleText: "Forget"
                    idleHoverColor: Theme.subtleTint
                    idleTopLeftRadius: UserInterface.innerRadius
                    idleBottomLeftRadius: UserInterface.innerRadius
                    onConfirmed: {
                      if (root.expandedSsid === netItem.ssid)
                        root.expandedSsid = "";
                      if (NetworkService.errorSsid === netItem.ssid)
                        NetworkService.clearConnectError();
                      NetworkService.forgetWifi(netItem.ssid);
                    }

                    Behavior on opacity {
                      EffectAnimation {}
                    }
                  }
                }
              }

              Item {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: rowWrap.bottom
                anchors.topMargin: root.gutterSpace
                height: Math.max(0, netItem.height - netItem.collapsedHeight - root.gutterSpace)
                clip: true
                opacity: netItem.expandProgress
                visible: netItem.expandProgress > 0.01

                PasswordInput {
                  id: passwordInput
                  anchors.left: parent.left
                  anchors.right: parent.right
                  anchors.top: parent.top
                  height: passwordInput.inputHeight
                  winW: root.winW
                  winH: root.winH
                  enabled: netItem.isExpanded
                  surfaceColor: Theme.overlayBackdrop
                  eyeHoverColor: Theme.subtleTint
                  fontSize: root.subLabelFontSize
                  placeholderText: netItem.hasError ? NetworkService.connectError : "Password"
                  requireNonEmpty: true
                  loading: netItem.isConnecting
                  hasError: netItem.hasError
                  onTextEdited: value => {
                    if (value.length > 0 && NetworkService.errorSsid === netItem.ssid)
                      NetworkService.clearConnectError();
                  }
                  onSubmitted: value => {
                    passwordInput.clear();
                    if (value.length === 0)
                      return;
                    if (value.length < 8) {
                      NetworkService.errorSsid = netItem.ssid;
                      NetworkService.connectError = "Password must be at least 8 characters";
                      root.expandedSsid = netItem.ssid;
                    } else {
                      NetworkService.connectWifi(netItem.ssid, value);
                    }
                    Qt.callLater(() => {
                      if (netItem.isExpanded)
                        passwordInput.focusInput();
                    });
                  }
                }
              }
            }
          }
          }
        }

        SettingsSection {
          Layout.fillWidth: true
          winW: root.winW
          winH: root.winH
          icon: "tune"
          title: "Manage"

          Item {
            visible: NetworkService.wifiEnabled && NetworkService.wifiDevice !== null
            Layout.fillWidth: true
            Layout.preferredHeight: root.rowHeight

            InteractiveSurface {
              anchors {
                fill: parent
                leftMargin: -root.sectionSpace
                rightMargin: -root.sectionSpace
              }
              radius: UserInterface.baseRadius
              color: "transparent"
              hoverColor: Theme.subtleTint
              rippleColor: Theme.primary
              pressedScale: 0.99
              interactive: !viewStack.showingSubView
              onClicked: viewStack.push(Qt.resolvedUrl("HiddenNetworkView.qml"))

              SettingsRow {
                anchors {
                  fill: parent
                  leftMargin: root.sectionSpace
                  rightMargin: root.sectionSpace
                }
                winW: root.winW
                winH: root.winH
                icon: "wifi_find"
                title: "Hidden Network"
                subtitle: "Connect to a network that doesn't broadcast its name"

                Text {
                  text: "chevron_right"
                  font.family: UserInterface.iconFont
                  font.pixelSize: root.iconSize
                  color: Theme.text
                }
              }
            }
          }

          Item {
            visible: NetworkService.wifiDevice !== null
            Layout.fillWidth: true
            Layout.preferredHeight: root.rowHeight

            InteractiveSurface {
              anchors {
                fill: parent
                leftMargin: -root.sectionSpace
                rightMargin: -root.sectionSpace
              }
              radius: UserInterface.baseRadius
              color: "transparent"
              hoverColor: Theme.subtleTint
              rippleColor: Theme.primary
              pressedScale: 0.99
              interactive: !viewStack.showingSubView
              onClicked: viewStack.push(Qt.resolvedUrl("SavedNetworksView.qml"))

              SettingsRow {
                anchors {
                  fill: parent
                  leftMargin: root.sectionSpace
                  rightMargin: root.sectionSpace
                }
                winW: root.winW
                winH: root.winH
                icon: "history"
                title: "Saved Networks"
                subtitle: "Manage saved Wi-Fi profiles, including out-of-range ones"

                Text {
                  text: "chevron_right"
                  font.family: UserInterface.iconFont
                  font.pixelSize: root.iconSize
                  color: Theme.text
                }
              }
            }
          }

          Item {
            Layout.fillWidth: true
            Layout.preferredHeight: root.rowHeight

            InteractiveSurface {
              anchors {
                fill: parent
                leftMargin: -root.sectionSpace
                rightMargin: -root.sectionSpace
              }
              radius: UserInterface.baseRadius
              color: "transparent"
              hoverColor: Theme.subtleTint
              rippleColor: Theme.primary
              pressedScale: 0.99
              interactive: !viewStack.showingSubView
              onClicked: viewStack.push(Qt.resolvedUrl("VpnView.qml"))

              SettingsRow {
                anchors {
                  fill: parent
                  leftMargin: root.sectionSpace
                  rightMargin: root.sectionSpace
                }
                winW: root.winW
                winH: root.winH
                icon: "vpn_key"
                title: "VPN"
                subtitle: "Manage OpenVPN and WireGuard connections"

                Text {
                  text: "chevron_right"
                  font.family: UserInterface.iconFont
                  font.pixelSize: root.iconSize
                  color: Theme.text
                }
              }
            }
          }

          Item {
            Layout.fillWidth: true
            Layout.preferredHeight: root.rowHeight

            InteractiveSurface {
              anchors {
                fill: parent
                leftMargin: -root.sectionSpace
                rightMargin: -root.sectionSpace
              }
              radius: UserInterface.baseRadius
              color: "transparent"
              hoverColor: Theme.subtleTint
              rippleColor: Theme.primary
              pressedScale: 0.99
              interactive: !viewStack.showingSubView
              onClicked: viewStack.push(Qt.resolvedUrl("NetworkUsageView.qml"))

              SettingsRow {
                anchors {
                  fill: parent
                  leftMargin: root.sectionSpace
                  rightMargin: root.sectionSpace
                }
                winW: root.winW
                winH: root.winH
                icon: "data_usage"
                title: "Data Usage"
                subtitle: "Track usage, limits, and per-app traffic"

                Text {
                  text: "chevron_right"
                  font.family: UserInterface.iconFont
                  font.pixelSize: root.iconSize
                  color: Theme.text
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
