pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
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
  readonly property real iconSize: UserInterface.size(winW, winH, "bodyWide")
  readonly property real labelFontSize: UserInterface.size(winW, winH, "bodyCompact")
  readonly property real subLabelFontSize: UserInterface.size(winW, winH, "labelMedium")
  readonly property real actionSize: UserInterface.size(winW, winH, "titleLarge")

  ColumnLayout {
    anchors {
      fill: parent
      margins: wifiRoot.layoutSpace
    }
    spacing: wifiRoot.sectionSpace

    RowLayout {
      Layout.fillWidth: true
      spacing: wifiRoot.sectionSpace

      Rectangle {
        Layout.preferredWidth: wifiRoot.actionSize
        Layout.preferredHeight: wifiRoot.actionSize
        radius: UserInterface.baseRadius
        color: Theme.surface

        HoverPlate {
          radius: parent.radius
          surfaceColor: Theme.overlay
          hovered: wifiBackMouse.containsMouse
          pressed: wifiBackMouse.pressed
          pressedScale: 0.94
        }

        Text {
          anchors.centerIn: parent
          text: "arrow_back"
          font.family: UserInterface.iconFont
          font.pixelSize: wifiRoot.iconSize
          color: Theme.text
        }

        Ripple {
          id: wifiBackRipple
          cornerRadius: parent.radius
          rippleColor: Theme.primary
        }

        MouseArea {
          id: wifiBackMouse
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onPressed: mouse => wifiBackRipple.trigger(mouse.x, mouse.y)
          onClicked: QuickSettingsService.closePopups()
        }
      }

      Text {
        Layout.fillWidth: true
        text: "Wi-Fi Networks"
        font.family: UserInterface.textFont
        font.pixelSize: wifiRoot.headerFontSize
        font.weight: Font.Bold
        color: Theme.text
        verticalAlignment: Text.AlignVCenter
      }

      Rectangle {
        Layout.preferredWidth: wifiRoot.actionSize
        Layout.preferredHeight: wifiRoot.actionSize
        radius: UserInterface.baseRadius
        color: Theme.surface

        HoverPlate {
          radius: parent.radius
          surfaceColor: Theme.overlay
          hovered: rescanMouse.containsMouse
          pressed: rescanMouse.pressed
          pressedScale: 0.94
        }

        Text {
          anchors.centerIn: parent
          text: "refresh"
          font.family: UserInterface.iconFont
          font.pixelSize: wifiRoot.iconSize
          color: NetworkService.scanning ? Theme.primary : Theme.text
        }

        Ripple {
          id: rescanRipple
          cornerRadius: parent.radius
          rippleColor: Theme.primary
        }

        MouseArea {
          id: rescanMouse
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onPressed: mouse => rescanRipple.trigger(mouse.x, mouse.y)
          onClicked: NetworkService.rescanWifi()
        }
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
      clip: true
      spacing: wifiRoot.gutterSpace
      model: NetworkService.wifiNetworks

      delegate: Rectangle {
        id: netRow
        required property var modelData

        readonly property real baseHeight: UserInterface.size(wifiRoot.winW, wifiRoot.winH, "headlineSmall")
        readonly property bool isExpanded: QuickSettingsService.passwordTargetSsid === modelData.ssid && !modelData.inUse
        readonly property color fgColor: modelData.inUse ? Theme.background : Theme.text
        readonly property color subColor: modelData.inUse ? Theme.background : Theme.muted
        readonly property bool isConnecting: NetworkService.connectingSsid === modelData.ssid

        width: wifiList.width
        height: isExpanded ? (rowContent.implicitHeight + wifiRoot.sectionSpace) : baseHeight
        radius: UserInterface.baseRadius
        color: modelData.inUse ? Theme.primary : Theme.surface
        clip: true

        Behavior on height {
          NumberAnimation {
            duration: Motion.durationShort
            easing.type: Easing.Bezier
            easing.bezierCurve: Motion.expressiveSpatial
          }
        }

        ColumnLayout {
          id: rowContent
          anchors {
            left: parent.left
            right: parent.right
            top: parent.top
          }
          spacing: wifiRoot.sectionSpace

          Item {
            Layout.fillWidth: true
            Layout.preferredHeight: netRow.baseHeight

            HoverPlate {
              radius: netRow.radius
              surfaceColor: Theme.overlay
              hovered: netMouse.containsMouse && !netRow.modelData.inUse
              pressed: netMouse.pressed && !netRow.modelData.inUse
              pressedScale: 0.98
            }

            RowLayout {
              anchors {
                fill: parent
                leftMargin: wifiRoot.sectionSpace
                rightMargin: wifiRoot.sectionSpace
              }
              spacing: wifiRoot.sectionSpace

              Text {
                text: NetworkService.signalIcon(netRow.modelData.signal)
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
                  visible: netRow.modelData.inUse || netRow.isConnecting
                  Layout.fillWidth: true
                  text: netRow.isConnecting ? "Connecting..." : "Connected"
                  font.family: UserInterface.textFont
                  font.pixelSize: wifiRoot.subLabelFontSize
                  color: netRow.subColor
                  opacity: 0.85
                }
              }

              Text {
                visible: netRow.modelData.secure && !netRow.modelData.inUse
                text: netRow.isExpanded ? "expand_less" : "lock"
                font.family: UserInterface.iconFont
                font.pixelSize: wifiRoot.subLabelFontSize + 4
                color: netRow.subColor
              }
            }

            Ripple {
              id: netRipple
              cornerRadius: netRow.radius
              rippleColor: netRow.modelData.inUse ? Theme.background : Theme.primary
            }

            MouseArea {
              id: netMouse
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onPressed: mouse => netRipple.trigger(mouse.x, mouse.y)
              onClicked: QuickSettingsService.handleWifiNetworkClick(netRow.modelData)
            }
          }

          RowLayout {
            visible: netRow.isExpanded
            Layout.fillWidth: true
            Layout.leftMargin: wifiRoot.sectionSpace
            Layout.rightMargin: wifiRoot.sectionSpace
            Layout.bottomMargin: wifiRoot.gutterSpace
            spacing: wifiRoot.gutterSpace

            Rectangle {
              Layout.fillWidth: true
              Layout.preferredHeight: UserInterface.size(wifiRoot.winW, wifiRoot.winH, "titleLarge")
              radius: UserInterface.baseRadius
              color: Theme.background
              border.width: rowPasswordInput.activeFocus ? 1 : 0
              border.color: (NetworkService.errorSsid === netRow.modelData.ssid && NetworkService.connectError.length > 0) ? "#eb6f92" : Theme.primary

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
                  font.pixelSize: wifiRoot.subLabelFontSize + 1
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

                Rectangle {
                  Layout.preferredWidth: UserInterface.size(wifiRoot.winW, wifiRoot.winH, "titleSmall")
                  Layout.preferredHeight: UserInterface.size(wifiRoot.winW, wifiRoot.winH, "titleSmall")
                  radius: UserInterface.baseRadius
                  color: "transparent"

                  HoverPlate {
                    radius: parent.radius
                    surfaceColor: Theme.overlay
                    hovered: eyeMouse.containsMouse
                    pressed: eyeMouse.pressed
                    pressedScale: 0.94
                  }

                  Text {
                    anchors.centerIn: parent
                    text: QuickSettingsService.showPassword ? "visibility_off" : "visibility"
                    font.family: UserInterface.iconFont
                    font.pixelSize: wifiRoot.labelFontSize + 2
                    color: Theme.muted
                  }

                  MouseArea {
                    id: eyeMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                      QuickSettingsService.toggleShowPassword();
                      rowPasswordInput.forceActiveFocus();
                    }
                  }
                }
              }
            }

            Rectangle {
              Layout.preferredWidth: UserInterface.size(wifiRoot.winW, wifiRoot.winH, "titleLarge")
              Layout.preferredHeight: UserInterface.size(wifiRoot.winW, wifiRoot.winH, "titleLarge")
              radius: UserInterface.baseRadius
              color: rowPasswordInput.text.length > 0 ? Theme.primary : Theme.overlay
              opacity: rowPasswordInput.text.length > 0 ? 1.0 : 0.6

              HoverPlate {
                radius: parent.radius
                surfaceColor: Theme.overlay
                hovered: connectBtnMouse.containsMouse && rowPasswordInput.text.length > 0
                pressed: connectBtnMouse.pressed && rowPasswordInput.text.length > 0
                pressedScale: 0.94
              }

              Text {
                anchors.centerIn: parent
                text: "arrow_forward"
                font.family: UserInterface.iconFont
                font.pixelSize: wifiRoot.labelFontSize + 4
                color: rowPasswordInput.text.length > 0 ? Theme.background : Theme.muted
              }

              MouseArea {
                id: connectBtnMouse
                anchors.fill: parent
                enabled: rowPasswordInput.text.length > 0
                hoverEnabled: true
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: QuickSettingsService.submitPassword(netRow.modelData.ssid, rowPasswordInput.text)
              }
            }
          }

          Text {
            visible: netRow.isExpanded && NetworkService.errorSsid === netRow.modelData.ssid && NetworkService.connectError.length > 0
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
