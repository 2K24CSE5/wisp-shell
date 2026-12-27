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

  readonly property real headerFontSize: UserInterface.size(winW, winH, "bodyLarge")
  readonly property real iconSize: UserInterface.size(winW, winH, "bodyLarge")
  readonly property real labelFontSize: UserInterface.size(winW, winH, "bodyCompact")
  readonly property real subLabelFontSize: UserInterface.size(winW, winH, "labelMedium")
  readonly property real actionSize: UserInterface.size(winW, winH, "titleLarge")

  readonly property real rowHeight: UserInterface.size(winW, winH, "headlineMedium")
  readonly property real inputHeight: UserInterface.size(winW, winH, "titleLarge")
  readonly property real eyeButtonSize: UserInterface.size(winW, winH, "titleSmall")
  readonly property real submitButtonSize: Math.max(24, inputHeight - (gutterSpace * 2))
  readonly property real lockIconSize: subLabelFontSize + 4
  readonly property real inputFontSize: subLabelFontSize + 1
  readonly property real eyeIconSize: labelFontSize + 2
  readonly property real submitIconSize: labelFontSize + 4
  readonly property real inputRadius: Math.max(4, UserInterface.baseRadius - gutterSpace)

  ColumnLayout {
    anchors {
      fill: parent
      margins: wifiRoot.layoutSpace
    }
    spacing: wifiRoot.sectionSpace

    ViewHeader {
      winW: wifiRoot.winW
      winH: wifiRoot.winH
      title: "Wi-Fi Networks"
      titleRole: "bodyLarge"
      onBackClicked: QuickSettingsService.closePopups()

      RefreshButton {
        winW: wifiRoot.winW
        winH: wifiRoot.winH
        buttonSize: wifiRoot.actionSize
        iconSize: wifiRoot.iconSize
        loading: NetworkService.scanning
        onClicked: NetworkService.scanning ? NetworkService.stopScan() : NetworkService.rescanWifi()
      }
    }

    Text {
      visible: !NetworkService.wifiEnabled || (NetworkService.wifiNetworks.length === 0 && !NetworkService.scanning)
      Layout.fillWidth: true
      Layout.fillHeight: true
      horizontalAlignment: Text.AlignHCenter
      verticalAlignment: Text.AlignVCenter
      text: !NetworkService.wifiEnabled ? "Wi-Fi is turned off" : "No networks found"
      font.family: UserInterface.textFont
      font.pixelSize: wifiRoot.labelFontSize
      color: Theme.muted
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

    ListView {
      id: wifiList
      visible: NetworkService.wifiEnabled && NetworkService.wifiNetworks.length > 0
      Layout.fillWidth: true
      Layout.fillHeight: true
      spacing: wifiRoot.gutterSpace
      model: ScriptModel {
        values: NetworkService.wifiNetworks
        objectProp: "ssid"
      }
      clip: true

      move: Transition {
        SpatialAnimation {
          properties: "x,y"
        }
      }

      add: Transition {
        ParallelAnimation {
          EffectAnimation {
            property: "opacity"
            from: 0.0
            to: 1.0
          }
          SpatialAnimation {
            property: "scale"
            from: 0.94
            to: 1.0
          }
        }
      }

      remove: Transition {
        ParallelAnimation {
          EffectAnimation {
            property: "opacity"
            to: 0.0
          }
          SpatialAnimation {
            property: "scale"
            to: 0.94
          }
        }
      }

      displaced: Transition {
        SpatialAnimation {
          properties: "x,y"
        }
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

        width: wifiList.width
        height: isExpanded ? (rowContent.implicitHeight + wifiRoot.sectionSpace) : wifiRoot.rowHeight
        radius: UserInterface.baseRadius
        color: isConnected ? Theme.primaryTint : Theme.surface
        clip: true

        Behavior on height {
          SpatialAnimation {}
        }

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
            hoverColor: Theme.overlay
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

              ConfirmActionButton {
                visible: netRow.modelData.known
                winW: wifiRoot.winW
                winH: wifiRoot.winH
                btnSize: wifiRoot.eyeButtonSize
                idleBackgroundColor: "transparent"
                idleHoverColor: netRow.isConnected ? Theme.primaryTint : Theme.overlay
                idleRippleColor: Theme.primary
                idleIconColor: netRow.subColor
                idleHoverIconColor: Theme.error
                onConfirmed: NetworkService.forgetWifi(netRow.modelData.ssid)
              }

              Text {
                visible: netRow.modelData.secure && !netRow.isConnected
                text: netRow.isExpanded ? "expand_less" : "lock"
                font.family: UserInterface.iconFont
                font.pixelSize: wifiRoot.lockIconSize
                color: netRow.subColor
              }
            }
          }

          Rectangle {
            id: passwordBox
            visible: netRow.isExpanded
            Layout.fillWidth: true
            Layout.leftMargin: wifiRoot.sectionSpace
            Layout.rightMargin: wifiRoot.sectionSpace
            Layout.bottomMargin: netRow.hasError ? 0 : wifiRoot.gutterSpace
            Layout.preferredHeight: wifiRoot.inputHeight
            radius: UserInterface.baseRadius
            color: Theme.overlay

            readonly property bool canSubmit: rowPasswordInput.text.length > 0

            MouseArea {
              anchors.fill: parent
              cursorShape: Qt.IBeamCursor
              onPressed: mouse => {
                rowPasswordInput.forceActiveFocus();
                mouse.accepted = false;
              }
            }

            RowLayout {
              anchors {
                fill: parent
                leftMargin: wifiRoot.sectionSpace
                rightMargin: wifiRoot.gutterSpace
              }
              spacing: wifiRoot.gutterSpace

              TextInput {
                id: rowPasswordInput
                Layout.fillWidth: true
                Layout.fillHeight: true
                verticalAlignment: TextInput.AlignVCenter
                echoMode: QuickSettingsService.showPassword ? TextInput.Normal : TextInput.Password
                font.family: UserInterface.textFont
                font.pixelSize: wifiRoot.inputFontSize
                color: Theme.text
                clip: true
                selectByMouse: true
                onTextChanged: {
                  if (NetworkService.errorSsid === netRow.modelData.ssid)
                    NetworkService.clearConnectError();
                }
                onVisibleChanged: {
                  if (visible) {
                    text = "";
                    Qt.callLater(() => rowPasswordInput.forceActiveFocus());
                  }
                }
                onAccepted: QuickSettingsService.submitPassword(netRow.modelData.ssid, text)

                Text {
                  anchors.fill: parent
                  verticalAlignment: TextInput.AlignVCenter
                  text: "Password"
                  font: rowPasswordInput.font
                  color: Theme.muted
                  visible: rowPasswordInput.text.length === 0
                }
              }

              IconButton {
                Layout.preferredWidth: wifiRoot.eyeButtonSize
                Layout.preferredHeight: wifiRoot.eyeButtonSize
                winW: wifiRoot.winW
                winH: wifiRoot.winH
                radius: wifiRoot.inputRadius
                icon: QuickSettingsService.showPassword ? "visibility_off" : "visibility"
                buttonSize: wifiRoot.eyeButtonSize
                iconSize: wifiRoot.eyeIconSize
                backgroundColor: "transparent"
                hoverColor: Theme.surface
                iconColor: Theme.muted
                hoverIconColor: Theme.text
                onClicked: {
                  QuickSettingsService.toggleShowPassword();
                  rowPasswordInput.forceActiveFocus();
                }
              }

              InteractiveSurface {
                Layout.preferredWidth: wifiRoot.submitButtonSize
                Layout.preferredHeight: wifiRoot.submitButtonSize
                radius: wifiRoot.inputRadius
                color: passwordBox.canSubmit ? Theme.primary : Theme.surface
                hoverColor: Qt.lighter(Theme.primary, 1.12)
                rippleColor: Theme.background
                interactive: passwordBox.canSubmit
                opacity: passwordBox.canSubmit ? 1.0 : 0.65
                pressedScale: 0.94
                onClicked: QuickSettingsService.submitPassword(netRow.modelData.ssid, rowPasswordInput.text)

                Text {
                  anchors.centerIn: parent
                  text: "arrow_forward"
                  font.family: UserInterface.iconFont
                  font.pixelSize: wifiRoot.submitIconSize
                  color: passwordBox.canSubmit ? Theme.background : Theme.muted
                }
              }
            }
          }

          Text {
            visible: netRow.hasError
            Layout.fillWidth: true
            Layout.leftMargin: wifiRoot.sectionSpace
            Layout.rightMargin: wifiRoot.sectionSpace
            Layout.bottomMargin: wifiRoot.gutterSpace
            text: NetworkService.connectError
            wrapMode: Text.WordWrap
            font.family: UserInterface.textFont
            font.pixelSize: wifiRoot.subLabelFontSize
            color: Theme.error
          }
        }
      }
    }
  }
}
