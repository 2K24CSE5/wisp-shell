pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services
import qs.configs

Item {
  id: shellRoot

  Component {
    id: wifiPopupComponent
    WifiPopup {}
  }

  Component {
    id: bluetoothPopupComponent
    BluetoothPopup {}
  }

  Component {
    id: audioPopupComponent
    AudioPopup {}
  }

  Modal {
    id: quickSettingsModal
    namespace: "wisp-quick-settings"
    open: QuickSettingsService.isOpen
    needsKeyboard: true
    anchoredToRect: QuickSettingsService.anchorRect.width > 0
    anchorRect: QuickSettingsService.anchorRect
    anchorAbove: !WidgetsService.widgetsAtTop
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
}
