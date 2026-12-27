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
    anchoredToRect: QuickSettingsService.anchorRect.width > 0
    anchorRect: QuickSettingsService.anchorRect
    anchorAbove: !WidgetsService.widgetsAtTop
    cardWidthFor: (w, h) => UserInterface.size(w, h, "quickSettingsWidth")
    cardHeightFor: (w, h) => 0
    onDismissed: QuickSettingsService.close()
    onPresentedChanged: {
      if (!presented && !QuickSettingsService.isOpen)
        QuickSettingsService.closePopups();
    }

    Item {
      id: root

      property real winW: 0
      property real winH: 0

      readonly property real layoutSpace: UserInterface.space(winW, winH, "layout")
      readonly property real sectionSpace: UserInterface.space(winW, winH, "section")
      readonly property real gutterSpace: UserInterface.space(winW, winH, "gutter")
      readonly property real headerFontSize: UserInterface.size(winW, winH, "bodyLarge")
      readonly property real mainHeight: bodyLayout.implicitHeight + (layoutSpace * 2)
      readonly property real subViewHeight: UserInterface.size(winW, winH, "quickSettingsHeight")

      readonly property url activeSubViewUrl: {
        if (QuickSettingsService.activePopup === "wifi")
          return Qt.resolvedUrl("WifiView.qml");
        if (QuickSettingsService.activePopup === "bluetooth")
          return Qt.resolvedUrl("BluetoothView.qml");
        if (QuickSettingsService.activePopup === "audio")
          return Qt.resolvedUrl("AudioView.qml");
        if (QuickSettingsService.activePopup === "brightness")
          return Qt.resolvedUrl("BrightnessView.qml");
        if (QuickSettingsService.activePopup === "nightlight")
          return Qt.resolvedUrl("NightLightView.qml");
        return "";
      }

      implicitHeight: QuickSettingsService.popupOpen ? subViewHeight : mainHeight
      clip: true

      Behavior on implicitHeight {
        enabled: quickSettingsModal.presented
        SpatialAnimation {
          duration: Motion.durationMedium
        }
      }

      Keys.onEscapePressed: event => {
        if (QuickSettingsService.popupOpen) {
          QuickSettingsService.closePopups();
          event.accepted = true;
        }
      }

      onActiveSubViewUrlChanged: {
        if (activeSubViewUrl.toString().length > 0)
          viewStack.push(activeSubViewUrl);
        else
          viewStack.pop();
      }

      ViewStack {
        id: viewStack
        anchors.fill: parent
        winW: root.winW
        winH: root.winH

        ColumnLayout {
          id: bodyLayout
          anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            margins: root.layoutSpace
          }
          spacing: root.sectionSpace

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
              visible: BrightnessService.nightLightAvailable
              winW: root.winW
              winH: root.winH
              icon: "nightlight"
              title: "Night Light"
              subtitle: BrightnessService.nightLightTemp + "K"
              subtitleVisible: BrightnessService.nightLightEnabled
              active: BrightnessService.nightLightEnabled
              expandable: true
              expanded: QuickSettingsService.activePopup === "nightlight"
              onClicked: BrightnessService.toggleNightLight()
              onExpandClicked: QuickSettingsService.openPopup("nightlight")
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

          Rectangle {
            Layout.fillWidth: true
            implicitHeight: slidersCol.implicitHeight + (root.sectionSpace * 2)
            radius: UserInterface.baseRadius
            color: Theme.surface

            ColumnLayout {
              id: slidersCol
              anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                margins: root.sectionSpace
              }
              spacing: root.sectionSpace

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
                expandable: true
                expanded: QuickSettingsService.activePopup === "brightness"
                valueText: BrightnessService.brightnessPercent + "%"
                onMoved: newValue => BrightnessService.setBrightness(newValue)
                onExpandClicked: QuickSettingsService.openPopup("brightness")
              }
            }
          }
        }
      }
    }
  }
}
