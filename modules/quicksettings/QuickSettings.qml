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
    canGoBack: QuickSettingsService.popupOpen
    needsKeyboard: true
    onBackRequested: QuickSettingsService.closePopups()
    anchoredToRect: QuickSettingsService.anchorRect.width > 0
    anchorRect: QuickSettingsService.anchorRect
    anchorAbove: true
    cardWidthFor: (w, h) => UserInterface.size(w, h, "quickSettingsWidth")
    cardHeightFor: (w, h) => UserInterface.size(w, h, "quickSettingsHeight")
    onDismissed: QuickSettingsService.close()

    Item {
      id: root

      property real winW: 0
      property real winH: 0

      readonly property real layoutSpace: UserInterface.space(winW, winH, "layout")
      readonly property real sectionSpace: UserInterface.space(winW, winH, "section")
      readonly property real headerFontSize: UserInterface.size(winW, winH, "bodyLarge")
      readonly property real headerButtonSize: UserInterface.size(winW, winH, "titleLarge")
      readonly property real headerIconSize: UserInterface.size(winW, winH, "bodyMedium")

      readonly property url activeSubViewUrl: {
        if (QuickSettingsService.activePopup === "wifi")
          return Qt.resolvedUrl("WifiView.qml");
        if (QuickSettingsService.activePopup === "bluetooth")
          return Qt.resolvedUrl("BluetoothView.qml");
        if (QuickSettingsService.activePopup === "audio")
          return Qt.resolvedUrl("AudioView.qml");
        if (QuickSettingsService.activePopup === "brightness")
          return Qt.resolvedUrl("BrightnessView.qml");
        if (QuickSettingsService.activePopup === "power")
          return Qt.resolvedUrl("PowerView.qml");
        return "";
      }

      clip: true

      Component.onCompleted: {
        if (activeSubViewUrl.toString().length > 0)
          viewStack.push(activeSubViewUrl);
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

          Header {
            showBack: false
            winW: root.winW
            winH: root.winH
            title: "Quick Settings"
            fontSize: root.headerFontSize

            IconButton {
              winW: root.winW
              winH: root.winH
              icon: "power_settings_new"
              buttonSize: root.headerButtonSize
              iconSize: root.headerIconSize
              backgroundColor: Theme.surfaceBackdrop
              onClicked: QuickSettingsService.openPopup("power")
            }
          }

          GridLayout {
            Layout.fillWidth: true
            columns: 2
            rowSpacing: root.sectionSpace
            columnSpacing: root.sectionSpace

            ActionTile {
              Layout.columnSpan: BluetoothService.available ? 1 : 2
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

            ActionTile {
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
          }

          RowLayout {
            Layout.fillWidth: true
            spacing: root.sectionSpace

            ActionTile {
              visible: BrightnessService.nightLightAvailable
              winW: root.winW
              winH: root.winH
              compact: true
              icon: "nightlight"
              title: "Night"
              active: BrightnessService.nightLightEnabled
              onClicked: BrightnessService.toggleNightLight()
            }

            ActionTile {
              winW: root.winW
              winH: root.winH
              compact: true
              icon: NotificationService.doNotDisturb ? "notifications_off" : "notifications_active"
              title: "DND"
              active: Boolean(NotificationService.doNotDisturb)
              onClicked: NotificationService.toggleDoNotDisturb()
            }

            ActionTile {
              winW: root.winW
              winH: root.winH
              compact: true
              icon: Config.paletteMode === "light" ? "light_mode" : "dark_mode"
              title: Config.paletteMode === "light" ? "Light" : "Dark"
              active: Config.paletteMode === "light"
              onClicked: Config.saveSettings({
                paletteMode: Config.paletteMode === "light" ? "dark" : "light"
              })
            }

            ActionTile {
              winW: root.winW
              winH: root.winH
              compact: true
              icon: "coffee"
              title: "Awake"
              active: IdleService.keepAwake
              onClicked: IdleService.toggleKeepAwake()
            }
          }

          SliderCard {
            visible: AudioService.defaultSink !== null
            Layout.fillWidth: true
            winW: root.winW
            winH: root.winH
            interactive: !QuickSettingsService.popupOpen
            icon: AudioService.iconName
            label: "Volume"
            value: AudioService.volume
            maxValue: AudioService.maxVolume
            muted: AudioService.muted
            iconInteractive: true
            expandable: true
            expanded: QuickSettingsService.activePopup === "audio"
            valueText: AudioService.muted ? "Muted" : (AudioService.volumePercent + "%")
            onMoved: newValue => AudioService.setVolume(newValue)
            onIconClicked: AudioService.toggleMute()
            onExpandClicked: QuickSettingsService.openPopup("audio")
          }

          SliderCard {
            visible: BrightnessService.available || BrightnessService.externalDisplays.length > 0 || BrightnessService.auxLights.length > 0
            Layout.fillWidth: true
            winW: root.winW
            winH: root.winH
            interactive: !QuickSettingsService.popupOpen
            icon: BrightnessService.iconName
            label: "Brightness"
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
