pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.components
import qs.services
import qs.configs

Item {
  id: wifiRoot
  property real winW: 0
  property real winH: 0

  readonly property real layoutSpace: UserInterface.space(winW, winH, "layout")
  readonly property real sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property real gutterSpace: UserInterface.space(winW, winH, "gutter")

  readonly property real iconSize: UserInterface.size(winW, winH, "bodyLarge")
  readonly property real labelFontSize: UserInterface.size(winW, winH, "bodyCompact")
  readonly property real subLabelFontSize: UserInterface.size(winW, winH, "labelMedium")
  readonly property real actionSize: UserInterface.size(winW, winH, "titleLarge")

  readonly property real rowHeight: UserInterface.size(winW, winH, "headlineMedium")
  readonly property real eyeButtonSize: UserInterface.size(winW, winH, "titleSmall")
  readonly property real lockIconSize: subLabelFontSize + 4
  readonly property real inputFontSize: subLabelFontSize + 1

  ColumnLayout {
    anchors {
      fill: parent
      margins: wifiRoot.layoutSpace
    }
    spacing: wifiRoot.sectionSpace

    Header {
      winW: wifiRoot.winW
      winH: wifiRoot.winH
      title: "Wi-Fi Networks"
      titleRole: "bodyLarge"
      onBackClicked: QuickSettingsService.closePopups()

      IconButton {
        winW: wifiRoot.winW
        winH: wifiRoot.winH
        icon: "refresh"
        buttonSize: wifiRoot.actionSize
        iconSize: wifiRoot.iconSize
        backgroundColor: Theme.surfaceBackdrop
        loading: NetworkService.scanning
        onClicked: NetworkService.scanning ? NetworkService.stopScan() : NetworkService.rescanWifi()
      }
    }

    ColumnLayout {
      visible: !NetworkService.wifiEnabled || (NetworkService.wifiNetworks.length === 0 && !NetworkService.scanning)
      Layout.fillWidth: true
      Layout.fillHeight: true
      spacing: wifiRoot.sectionSpace

      Item {
        Layout.fillHeight: true
      }

      EmptyState {
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignHCenter
        winW: wifiRoot.winW
        winH: wifiRoot.winH
        icon: !NetworkService.wifiEnabled ? (NetworkService.isEthernet ? "lan" : "wifi_off") : "wifi_find"
        title: !NetworkService.wifiEnabled ? (NetworkService.isEthernet ? "Connected via Ethernet" : "Wi-Fi is turned off") : "No networks found"
        titleSize: wifiRoot.labelFontSize
        titleColor: Theme.muted
      }

      InteractiveSurface {
        visible: !NetworkService.wifiEnabled
        Layout.alignment: Qt.AlignHCenter
        implicitWidth: turnOnWifiLabel.implicitWidth + (wifiRoot.layoutSpace * 2)
        implicitHeight: wifiRoot.actionSize
        radius: UserInterface.baseRadius
        color: Theme.primary
        hoverColor: Qt.lighter(Theme.primary, 1.1)
        rippleColor: Theme.background
        pressedScale: 0.96
        onClicked: NetworkService.toggleWifi()

        Text {
          id: turnOnWifiLabel
          anchors.centerIn: parent
          text: "Turn on"
          font.family: UserInterface.textFont
          font.pixelSize: wifiRoot.labelFontSize
          font.weight: Font.DemiBold
          color: Theme.background
        }
      }

      Item {
        Layout.fillHeight: true
      }
    }

    Text {
      visible: NetworkService.wifiEnabled && NetworkService.wifiNetworks.length === 0 && NetworkService.scanning
      Layout.fillWidth: true
      Layout.fillHeight: true
      horizontalAlignment: Text.AlignHCenter
      verticalAlignment: Text.AlignVCenter
      text: "Scanning..."
      font.family: UserInterface.textFont
      font.pixelSize: wifiRoot.labelFontSize
      color: Theme.muted
    }

    AnimatedListView {
      id: wifiList
      visible: NetworkService.wifiEnabled && NetworkService.wifiNetworks.length > 0
      animationsEnabled: QuickSettingsService.isOpen
      Layout.fillWidth: true
      Layout.fillHeight: true
      spacing: wifiRoot.gutterSpace
      model: ScriptModel {
        values: NetworkService.wifiNetworks
        objectProp: "ssid"
      }

      SmoothScroll {}

      delegate: Rectangle {
        id: netRow
        required property var modelData

        readonly property bool isConnected: NetworkService.isWifi && NetworkService.ssid === modelData.ssid
        readonly property bool hasError: NetworkService.errorSsid === modelData.ssid && NetworkService.connectError.length > 0
        readonly property bool isExpanded: (QuickSettingsService.passwordTargetSsid === modelData.ssid || hasError) && !isConnected
        readonly property color fgColor: isConnected ? Theme.primary : Theme.text
        readonly property color subColor: isConnected ? Theme.primary : Theme.muted
        readonly property bool isConnecting: NetworkService.connectingSsid === modelData.ssid

        property real expandProgress: isExpanded ? 1.0 : 0.0

        onIsExpandedChanged: {
          if (isExpanded) {
            passwordBox.clear();
            Qt.callLater(() => {
              if (netRow.isExpanded)
                passwordBox.focusInput();
            });
          } else {
            passwordBox.inputItem.focus = false;
          }
        }

        readonly property real collapsedHeight: Math.round(wifiRoot.rowHeight)
        readonly property real expandedHeight: Math.round(wifiRoot.rowHeight + wifiRoot.sectionSpace + passwordBox.inputHeight + wifiRoot.sectionSpace)

        Behavior on expandProgress {
          enabled: wifiList.animationsReady && QuickSettingsService.isOpen
          SpatialAnimation {
            duration: Motion.durationShort
          }
        }

        width: wifiList.width
        implicitHeight: Math.round(collapsedHeight + (expandedHeight - collapsedHeight) * expandProgress)
        height: implicitHeight
        radius: UserInterface.baseRadius
        color: isConnected ? Theme.primaryTint : Theme.surfaceBackdrop
        clip: true

        ColumnLayout {
          id: rowContent
          anchors {
            left: parent.left
            right: parent.right
            top: parent.top
          }
          spacing: wifiRoot.sectionSpace

          InteractiveSurface {
            Layout.fillWidth: true
            Layout.preferredHeight: wifiRoot.rowHeight
            radius: netRow.radius
            color: "transparent"
            hoverColor: Theme.subtleTint
            showHover: !netRow.isConnected
            rippleColor: Theme.primary
            pressedScale: 0.98
            onClicked: QuickSettingsService.handleWifiNetworkClick(netRow.modelData)

            RowLayout {
              anchors {
                fill: parent
                leftMargin: wifiRoot.sectionSpace
                rightMargin: wifiRoot.sectionSpace
              }
              spacing: wifiRoot.sectionSpace

              Text {
                text: "wifi"
                font.family: UserInterface.iconFont
                font.pixelSize: wifiRoot.iconSize
                color: netRow.fgColor
              }

              ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                Text {
                  Layout.fillWidth: true
                  text: netRow.modelData.ssid
                  elide: Text.ElideRight
                  font.family: UserInterface.textFont
                  font.pixelSize: wifiRoot.labelFontSize
                  font.weight: Font.DemiBold
                  color: netRow.fgColor
                }

                Text {
                  visible: netRow.isConnected || netRow.isConnecting || netRow.modelData.known
                  Layout.fillWidth: true
                  text: netRow.isConnecting ? "Connecting..." : (netRow.isConnected ? "Connected" : "Saved")
                  font.family: UserInterface.textFont
                  font.pixelSize: wifiRoot.subLabelFontSize
                  color: netRow.subColor
                  opacity: 0.85
                }
              }

              ConfirmActions {
                visible: netRow.modelData.known
                Layout.alignment: Qt.AlignVCenter
                winW: wifiRoot.winW
                winH: wifiRoot.winH
                btnSize: wifiRoot.eyeButtonSize
                idleBackgroundColor: "transparent"
                idleHoverColor: netRow.isConnected ? Theme.primaryTint : Theme.overlayBackdrop
                idleRippleColor: Theme.primary
                idleIconColor: netRow.subColor
                idleHoverIconColor: Theme.error
                onConfirmed: NetworkService.forgetWifi(netRow.modelData.ssid)
              }

              Text {
                visible: netRow.modelData.secure && !netRow.isConnected
                Layout.alignment: Qt.AlignVCenter
                Layout.preferredWidth: wifiRoot.eyeButtonSize
                Layout.preferredHeight: wifiRoot.eyeButtonSize
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: "lock"
                font.family: UserInterface.iconFont
                font.pixelSize: wifiRoot.lockIconSize
                color: netRow.subColor
              }
            }
          }

          PasswordInput {
            id: passwordBox
            visible: netRow.isExpanded || netRow.expandProgress > 0.01
            opacity: netRow.expandProgress
            enabled: netRow.isExpanded
            Layout.fillWidth: true
            Layout.leftMargin: wifiRoot.sectionSpace
            Layout.rightMargin: wifiRoot.sectionSpace
            Layout.bottomMargin: wifiRoot.sectionSpace
            winW: wifiRoot.winW
            winH: wifiRoot.winH
            fontSize: wifiRoot.inputFontSize
            placeholderText: netRow.hasError ? NetworkService.connectError : "Password"
            placeholderSize: wifiRoot.inputFontSize
            hasError: netRow.hasError
            loading: netRow.isConnecting
            surfaceColor: Theme.overlayBackdrop
            eyeHoverColor: Theme.subtle
            requireNonEmpty: true
            showPassword: QuickSettingsService.showPassword
            externalToggle: true
            onToggleVisibilityRequested: QuickSettingsService.toggleShowPassword()
            onTextEdited: value => {
              if (value.length > 0 && NetworkService.errorSsid === netRow.modelData.ssid)
                NetworkService.clearConnectError();
            }
            onSubmitted: value => {
              passwordBox.clear();
              QuickSettingsService.submitPassword(netRow.modelData.ssid, value);
              Qt.callLater(() => {
                if (netRow.isExpanded)
                  passwordBox.focusInput();
              });
            }
          }
        }
      }
    }
  }
}
