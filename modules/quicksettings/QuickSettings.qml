pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services
import qs.configs

Item {
  id: shellRoot

  Modal {
    id: quickSettingsModal
    namespace: "wisp-quick-settings"
    open: QuickSettingsService.isOpen
    needsKeyboard: true
    cardWidthFor: (w, h) => UserInterface.size(w, h, "quickSettingsWidth")
    cardHeightFor: (w, h) => UserInterface.size(w, h, "quickSettingsHeight")

    popupOpen: QuickSettingsService.popupOpen
    popupComponent: {
      if (QuickSettingsService.activePopup === "wifi")
        return wifiPopupComponent;
      if (QuickSettingsService.activePopup === "bluetooth")
        return bluetoothPopupComponent;
      if (QuickSettingsService.activePopup === "audio")
        return audioPopupComponent;
      return null;
    }

    onPopupDismissed: QuickSettingsService.closePopups()
    onDismissed: QuickSettingsService.close()

    Item {
      id: root

      property real winW: 0
      property real winH: 0

      readonly property real layoutSpace: UserInterface.space(winW, winH, "layout")
      readonly property real sectionSpace: UserInterface.space(winW, winH, "section")
      readonly property real headerFontSize: UserInterface.size(winW, winH, "bodyLarge")

      implicitHeight: bodyLayout.implicitHeight + (layoutSpace * 2)

      ColumnLayout {
        id: bodyLayout
        anchors {
          left: parent.left
          right: parent.right
          top: parent.top
          margins: root.layoutSpace
        }
        spacing: root.layoutSpace

        Text {
          Layout.fillWidth: true
          text: "Quick Settings"
          font.family: UserInterface.textFont
          font.pixelSize: root.headerFontSize
          font.weight: Font.Bold
          color: Theme.text
          verticalAlignment: Text.AlignVCenter
        }

        GridLayout {
          Layout.fillWidth: true
          columns: 2
          rowSpacing: root.sectionSpace
          columnSpacing: root.sectionSpace

          QuickTile {
            winW: root.winW
            winH: root.winH
            icon: NetworkService.iconName
            title: NetworkService.isEthernet ? "Ethernet" : "Wi-Fi"
            subtitle: NetworkService.isEthernet ? "Connected" : (NetworkService.isWifi ? (NetworkService.ssid || "Connected") : "")
            subtitleVisible: NetworkService.isEthernet || NetworkService.isWifi
            active: NetworkService.isEthernet || NetworkService.wifiEnabled
            expandable: !NetworkService.isEthernet
            expanded: QuickSettingsService.activePopup === "wifi"
            onClicked: QuickSettingsService.handleNetworkTileClick()
            onExpandClicked: QuickSettingsService.openPopup("wifi")
          }

          QuickTile {
            visible: BluetoothService.available
            winW: root.winW
            winH: root.winH
            icon: BluetoothService.iconName
            title: "Bluetooth"
            subtitle: BluetoothService.connected ? (BluetoothService.connectedDeviceName || "Connected") : ""
            subtitleVisible: BluetoothService.connected
            active: BluetoothService.powered
            expandable: true
            expanded: QuickSettingsService.activePopup === "bluetooth"
            onClicked: BluetoothService.togglePower()
            onExpandClicked: QuickSettingsService.openPopup("bluetooth")
          }

          QuickTile {
            winW: root.winW
            winH: root.winH
            icon: NotificationService.doNotDisturb ? "notifications_off" : "notifications_active"
            title: "Do Not Disturb"
            active: Boolean(NotificationService.doNotDisturb)
            onClicked: NotificationService.toggleDoNotDisturb()
          }

          QuickTile {
            winW: root.winW
            winH: root.winH
            icon: Config.paletteMode === "light" ? "light_mode" : "dark_mode"
            title: "Theme"
            active: Config.paletteMode === "light"
            onClicked: Config.saveSettings({
              paletteMode: Config.paletteMode === "light" ? "dark" : "light"
            })
          }
        }

        QuickSlider {
          Layout.fillWidth: true
          winW: root.winW
          winH: root.winH
          interactive: !QuickSettingsService.popupOpen
          icon: AudioService.iconName
          value: AudioService.volume
          muted: AudioService.muted
          iconInteractive: true
          expandable: true
          expanded: QuickSettingsService.activePopup === "audio"
          valueText: AudioService.muted ? "Muted" : (AudioService.volumePercent + "%")
          onMoved: newValue => AudioService.setVolume(newValue)
          onIconClicked: AudioService.toggleMute()
          onExpandClicked: QuickSettingsService.openPopup("audio")
        }

        QuickSlider {
          visible: BrightnessService.available
          Layout.fillWidth: true
          winW: root.winW
          winH: root.winH
          interactive: !QuickSettingsService.popupOpen
          icon: BrightnessService.iconName
          value: BrightnessService.brightness
          iconInteractive: false
          valueText: BrightnessService.brightnessPercent + "%"
          onMoved: newValue => BrightnessService.setBrightness(newValue)
        }
      }
    }
  }

  Component {
    id: wifiPopupComponent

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
                        verticalAlignment: Text.AlignVCenter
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
                color: "#eb6f92"
              }
            }
          }
        }
      }
    }
  }

  Component {
    id: bluetoothPopupComponent

    Item {
      id: btRoot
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
          margins: btRoot.layoutSpace
        }
        spacing: btRoot.sectionSpace

        RowLayout {
          Layout.fillWidth: true
          spacing: btRoot.sectionSpace

          Rectangle {
            Layout.preferredWidth: btRoot.actionSize
            Layout.preferredHeight: btRoot.actionSize
            radius: UserInterface.baseRadius
            color: Theme.surface

            HoverPlate {
              radius: parent.radius
              surfaceColor: Theme.overlay
              hovered: btBackMouse.containsMouse
              pressed: btBackMouse.pressed
              pressedScale: 0.94
            }

            Text {
              anchors.centerIn: parent
              text: "arrow_back"
              font.family: UserInterface.iconFont
              font.pixelSize: btRoot.iconSize
              color: Theme.text
            }

            Ripple {
              id: btBackRipple
              cornerRadius: parent.radius
              rippleColor: Theme.primary
            }

            MouseArea {
              id: btBackMouse
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onPressed: mouse => btBackRipple.trigger(mouse.x, mouse.y)
              onClicked: QuickSettingsService.closePopups()
            }
          }

          Text {
            Layout.fillWidth: true
            text: "Bluetooth Devices"
            font.family: UserInterface.textFont
            font.pixelSize: btRoot.headerFontSize
            font.weight: Font.Bold
            color: Theme.text
            verticalAlignment: Text.AlignVCenter
          }

          Rectangle {
            Layout.preferredWidth: btRoot.actionSize
            Layout.preferredHeight: btRoot.actionSize
            radius: UserInterface.baseRadius
            color: Theme.surface

            HoverPlate {
              radius: parent.radius
              surfaceColor: Theme.overlay
              hovered: btScanMouse.containsMouse
              pressed: btScanMouse.pressed
              pressedScale: 0.94
            }

            Text {
              anchors.centerIn: parent
              text: "refresh"
              font.family: UserInterface.iconFont
              font.pixelSize: btRoot.iconSize
              color: BluetoothService.scanning ? Theme.primary : Theme.text
            }

            Ripple {
              id: btScanRipple
              cornerRadius: parent.radius
              rippleColor: Theme.primary
            }

            MouseArea {
              id: btScanMouse
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onPressed: mouse => btScanRipple.trigger(mouse.x, mouse.y)
              onClicked: BluetoothService.toggleScan()
            }
          }
        }

        Text {
          visible: !BluetoothService.powered || (BluetoothService.devices.length === 0 && !BluetoothService.scanning)
          Layout.fillWidth: true
          Layout.fillHeight: true
          horizontalAlignment: Text.AlignHCenter
          verticalAlignment: Text.AlignVCenter
          text: !BluetoothService.powered ? "Bluetooth is turned off" : "No devices found"
          font.family: UserInterface.textFont
          font.pixelSize: btRoot.labelFontSize
          color: Theme.muted
        }

        Text {
          visible: BluetoothService.powered && BluetoothService.devices.length === 0 && BluetoothService.scanning
          Layout.fillWidth: true
          Layout.fillHeight: true
          horizontalAlignment: Text.AlignHCenter
          verticalAlignment: Text.AlignVCenter
          text: "Scanning..."
          font.family: UserInterface.textFont
          font.pixelSize: btRoot.labelFontSize
          color: Theme.muted
        }

        ListView {
          id: btList
          visible: BluetoothService.powered && BluetoothService.devices.length > 0
          Layout.fillWidth: true
          Layout.fillHeight: true
          clip: true
          spacing: btRoot.gutterSpace
          model: BluetoothService.devices

          delegate: Rectangle {
            id: btRow
            required property var modelData

            width: btList.width
            height: UserInterface.size(btRoot.winW, btRoot.winH, "headlineSmall")
            radius: UserInterface.baseRadius
            color: modelData.connected ? Theme.primary : Theme.surface

            readonly property color fgColor: modelData.connected ? Theme.background : Theme.text
            readonly property color subColor: modelData.connected ? Theme.background : Theme.muted
            readonly property string displayName: modelData.name || modelData.deviceName || modelData.address || "Unknown device"

            HoverPlate {
              radius: btRow.radius
              surfaceColor: Theme.overlay
              hovered: btMouse.containsMouse && !btRow.modelData.connected
              pressed: btMouse.pressed && !btRow.modelData.connected
              pressedScale: 0.98
            }

            RowLayout {
              anchors {
                fill: parent
                leftMargin: btRoot.sectionSpace
                rightMargin: btRoot.sectionSpace
              }
              spacing: btRoot.sectionSpace

              Text {
                text: BluetoothService.deviceIcon(btRow.modelData)
                font.family: UserInterface.iconFont
                font.pixelSize: btRoot.iconSize
                color: btRow.fgColor
              }

              ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                Text {
                  Layout.fillWidth: true
                  text: btRow.displayName
                  elide: Text.ElideRight
                  font.family: UserInterface.textFont
                  font.pixelSize: btRoot.labelFontSize
                  font.weight: Font.DemiBold
                  color: btRow.fgColor
                }

                Text {
                  readonly property string statusText: BluetoothService.deviceStatusText(btRow.modelData)
                  visible: statusText.length > 0
                  Layout.fillWidth: true
                  text: statusText
                  elide: Text.ElideRight
                  font.family: UserInterface.textFont
                  font.pixelSize: btRoot.subLabelFontSize
                  color: btRow.subColor
                  opacity: 0.85
                }
              }
            }

            Ripple {
              id: btRipple
              cornerRadius: btRow.radius
              rippleColor: btRow.modelData.connected ? Theme.background : Theme.primary
            }

            MouseArea {
              id: btMouse
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onPressed: mouse => btRipple.trigger(mouse.x, mouse.y)
              onClicked: BluetoothService.toggleDeviceConnection(btRow.modelData)
            }
          }
        }
      }
    }
  }

  Component {
    id: audioPopupComponent

    Item {
      id: audioRoot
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
          margins: audioRoot.layoutSpace
        }
        spacing: audioRoot.sectionSpace

        RowLayout {
          Layout.fillWidth: true
          spacing: audioRoot.sectionSpace

          Rectangle {
            Layout.preferredWidth: audioRoot.actionSize
            Layout.preferredHeight: audioRoot.actionSize
            radius: UserInterface.baseRadius
            color: Theme.surface

            HoverPlate {
              radius: parent.radius
              surfaceColor: Theme.overlay
              hovered: audioBackMouse.containsMouse
              pressed: audioBackMouse.pressed
              pressedScale: 0.94
            }

            Text {
              anchors.centerIn: parent
              text: "arrow_back"
              font.family: UserInterface.iconFont
              font.pixelSize: audioRoot.iconSize
              color: Theme.text
            }

            Ripple {
              id: audioBackRipple
              cornerRadius: parent.radius
              rippleColor: Theme.primary
            }

            MouseArea {
              id: audioBackMouse
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onPressed: mouse => audioBackRipple.trigger(mouse.x, mouse.y)
              onClicked: QuickSettingsService.closePopups()
            }
          }

          Text {
            Layout.fillWidth: true
            text: "Audio"
            font.family: UserInterface.textFont
            font.pixelSize: audioRoot.headerFontSize
            font.weight: Font.Bold
            color: Theme.text
            verticalAlignment: Text.AlignVCenter
          }
        }

        Flickable {
          Layout.fillWidth: true
          Layout.fillHeight: true
          clip: true
          contentWidth: width
          contentHeight: audioContent.implicitHeight
          boundsBehavior: Flickable.StopAtBounds

          ColumnLayout {
            id: audioContent
            width: parent.width
            spacing: audioRoot.sectionSpace

            Text {
              Layout.fillWidth: true
              text: "OUTPUT"
              font.family: UserInterface.textFont
              font.pixelSize: audioRoot.subLabelFontSize
              font.weight: Font.Bold
              font.letterSpacing: 0.5
              color: Theme.muted
            }

            Text {
              visible: AudioService.sinks.length === 0
              Layout.fillWidth: true
              text: "No audio output devices found"
              font.family: UserInterface.textFont
              font.pixelSize: audioRoot.labelFontSize
              color: Theme.muted
            }

            Repeater {
              model: AudioService.sinks

              delegate: Rectangle {
                id: sinkRow
                required property var modelData

                Layout.fillWidth: true
                Layout.preferredHeight: UserInterface.size(audioRoot.winW, audioRoot.winH, "headlineSmall")
                radius: UserInterface.baseRadius
                color: modelData.isDefault ? Theme.primary : Theme.surface

                readonly property color fgColor: modelData.isDefault ? Theme.background : Theme.text
                readonly property color subColor: modelData.isDefault ? Theme.background : Theme.muted

                HoverPlate {
                  radius: sinkRow.radius
                  surfaceColor: Theme.overlay
                  hovered: sinkMouse.containsMouse && !sinkRow.modelData.isDefault
                  pressed: sinkMouse.pressed && !sinkRow.modelData.isDefault
                  pressedScale: 0.98
                }

                RowLayout {
                  anchors {
                    fill: parent
                    leftMargin: audioRoot.sectionSpace
                    rightMargin: audioRoot.sectionSpace
                  }
                  spacing: audioRoot.sectionSpace

                  Text {
                    text: sinkRow.modelData.name.toLowerCase().indexOf("head") !== -1 ? "headphones" : "speaker"
                    font.family: UserInterface.iconFont
                    font.pixelSize: audioRoot.iconSize
                    color: sinkRow.fgColor
                  }

                  ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    Text {
                      Layout.fillWidth: true
                      text: sinkRow.modelData.name
                      elide: Text.ElideRight
                      font.family: UserInterface.textFont
                      font.pixelSize: audioRoot.labelFontSize
                      font.weight: Font.DemiBold
                      color: sinkRow.fgColor
                    }

                    Text {
                      visible: sinkRow.modelData.isDefault
                      Layout.fillWidth: true
                      text: "Active"
                      font.family: UserInterface.textFont
                      font.pixelSize: audioRoot.subLabelFontSize
                      color: sinkRow.subColor
                      opacity: 0.85
                    }
                  }
                }

                Ripple {
                  id: sinkRipple
                  cornerRadius: sinkRow.radius
                  rippleColor: sinkRow.modelData.isDefault ? Theme.background : Theme.primary
                }

                MouseArea {
                  id: sinkMouse
                  anchors.fill: parent
                  hoverEnabled: true
                  cursorShape: Qt.PointingHandCursor
                  onPressed: mouse => sinkRipple.trigger(mouse.x, mouse.y)
                  onClicked: {
                    if (!sinkRow.modelData.isDefault)
                      AudioService.setDefaultSink(sinkRow.modelData.id);
                  }
                }
              }
            }

            Text {
              Layout.fillWidth: true
              Layout.topMargin: audioRoot.gutterSpace
              text: "INPUT"
              font.family: UserInterface.textFont
              font.pixelSize: audioRoot.subLabelFontSize
              font.weight: Font.Bold
              font.letterSpacing: 0.5
              color: Theme.muted
            }

            QuickSlider {
              visible: AudioService.defaultSource !== null
              Layout.fillWidth: true
              winW: audioRoot.winW
              winH: audioRoot.winH
              icon: AudioService.sourceIconName
              value: AudioService.sourceVolume
              muted: AudioService.sourceMuted
              iconInteractive: true
              valueText: AudioService.sourceMuted ? "Muted" : (AudioService.sourceVolumePercent + "%")
              onMoved: newValue => AudioService.setSourceVolume(newValue)
              onIconClicked: AudioService.toggleSourceMute()
            }

            Text {
              visible: AudioService.sources.length === 0
              Layout.fillWidth: true
              text: "No microphones found"
              font.family: UserInterface.textFont
              font.pixelSize: audioRoot.labelFontSize
              color: Theme.muted
            }

            Repeater {
              model: AudioService.sources

              delegate: Rectangle {
                id: sourceRow
                required property var modelData

                Layout.fillWidth: true
                Layout.preferredHeight: UserInterface.size(audioRoot.winW, audioRoot.winH, "headlineSmall")
                radius: UserInterface.baseRadius
                color: modelData.isDefault ? Theme.primary : Theme.surface

                readonly property color fgColor: modelData.isDefault ? Theme.background : Theme.text
                readonly property color subColor: modelData.isDefault ? Theme.background : Theme.muted

                HoverPlate {
                  radius: sourceRow.radius
                  surfaceColor: Theme.overlay
                  hovered: sourceMouse.containsMouse && !sourceRow.modelData.isDefault
                  pressed: sourceMouse.pressed && !sourceRow.modelData.isDefault
                  pressedScale: 0.98
                }

                RowLayout {
                  anchors {
                    fill: parent
                    leftMargin: audioRoot.sectionSpace
                    rightMargin: audioRoot.sectionSpace
                  }
                  spacing: audioRoot.sectionSpace

                  Text {
                    text: "mic"
                    font.family: UserInterface.iconFont
                    font.pixelSize: audioRoot.iconSize
                    color: sourceRow.fgColor
                  }

                  ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    Text {
                      Layout.fillWidth: true
                      text: sourceRow.modelData.name
                      elide: Text.ElideRight
                      font.family: UserInterface.textFont
                      font.pixelSize: audioRoot.labelFontSize
                      font.weight: Font.DemiBold
                      color: sourceRow.fgColor
                    }

                    Text {
                      visible: sourceRow.modelData.isDefault
                      Layout.fillWidth: true
                      text: "Active"
                      font.family: UserInterface.textFont
                      font.pixelSize: audioRoot.subLabelFontSize
                      color: sourceRow.subColor
                      opacity: 0.85
                    }
                  }
                }

                Ripple {
                  id: sourceRipple
                  cornerRadius: sourceRow.radius
                  rippleColor: sourceRow.modelData.isDefault ? Theme.background : Theme.primary
                }

                MouseArea {
                  id: sourceMouse
                  anchors.fill: parent
                  hoverEnabled: true
                  cursorShape: Qt.PointingHandCursor
                  onPressed: mouse => sourceRipple.trigger(mouse.x, mouse.y)
                  onClicked: {
                    if (!sourceRow.modelData.isDefault)
                      AudioService.setDefaultSource(sourceRow.modelData.id);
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
