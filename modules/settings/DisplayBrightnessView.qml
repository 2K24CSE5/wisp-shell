pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.configs
import qs.services
import qs.components

Item {
  id: root

  property real winW: 0
  property real winH: 0

  signal backClicked

  readonly property int layoutSpace: UserInterface.space(winW, winH, "layout")
  readonly property int headerActionSize: UserInterface.size(winW, winH, "titleLarge")
  readonly property int headerIconSize: UserInterface.size(winW, winH, "bodyLarge")

  ColumnLayout {
    anchors.fill: parent
    spacing: root.layoutSpace

    Header {
      winW: root.winW
      winH: root.winH
      title: "Brightness & Lights"
      onBackClicked: root.backClicked()

      IconButton {
        Layout.preferredWidth: root.headerActionSize
        Layout.preferredHeight: root.headerActionSize
        winW: root.winW
        winH: root.winH
        icon: "refresh"
        buttonSize: root.headerActionSize
        iconSize: root.headerIconSize
        backgroundColor: Theme.surfaceBackdrop
        onClicked: BrightnessService.refreshAll()
      }
    }

    Flickable {
      id: brightnessFlick
      Layout.fillWidth: true
      Layout.fillHeight: true
      contentWidth: width
      contentHeight: pageColumn.implicitHeight
      clip: true

      SmoothScroll {
        view: brightnessFlick
      }

      ColumnLayout {
        id: pageColumn
        width: brightnessFlick.width
        spacing: root.layoutSpace

        SettingsSection {
          visible: BrightnessService.available || BrightnessService.externalDisplays.length > 0
          winW: root.winW
          winH: root.winH
          icon: "brightness_medium"
          title: "Displays"

          SliderCard {
            visible: BrightnessService.available
            Layout.fillWidth: true
            winW: root.winW
            winH: root.winH
            cardColor: Theme.overlayBackdrop
            trackColor: Theme.subtle
            icon: BrightnessService.iconName
            label: "Built-in Display"
            value: BrightnessService.brightness
            valueText: BrightnessService.brightnessPercent + "%"
            onMoved: newValue => BrightnessService.setBrightness(newValue)
          }

          Repeater {
            model: BrightnessService.externalDisplays.length

            delegate: SliderCard {
              required property int index
              readonly property var item: BrightnessService.externalDisplays[index] || ({})
              Layout.fillWidth: true
              winW: root.winW
              winH: root.winH
              cardColor: Theme.overlayBackdrop
              trackColor: Theme.subtle
              icon: "monitor"
              label: item.name || ""
              value: item.value || 0
              valueText: (item.percent || 0) + "%"
              onMoved: newValue => BrightnessService.setExternalBrightness(item.bus, newValue)
            }
          }
        }

        SettingsSection {
          visible: BrightnessService.auxLights.length > 0
          winW: root.winW
          winH: root.winH
          icon: "lightbulb"
          title: "Other Lights"

          Repeater {
            model: BrightnessService.auxLights.length

            delegate: ColumnLayout {
              id: auxItem
              required property int index
              readonly property var item: BrightnessService.auxLights[index] || ({})
              Layout.fillWidth: true
              spacing: 0

              SettingsRow {
                visible: Boolean(auxItem.item.isBinary)
                winW: root.winW
                winH: root.winH
                icon: auxItem.item.icon || "lightbulb"
                title: auxItem.item.name || ""
                subtitle: (auxItem.item.current || 0) > 0 ? "On" : "Off"

                Toggle {
                  winW: root.winW
                  winH: root.winH
                  leftText: "Off"
                  rightText: "On"
                  checked: (auxItem.item.current || 0) > 0
                  onToggled: BrightnessService.toggleAuxLight(auxItem.item.id)
                }
              }

              SliderCard {
                visible: !Boolean(auxItem.item.isBinary)
                Layout.fillWidth: true
                winW: root.winW
                winH: root.winH
                cardColor: Theme.overlayBackdrop
                trackColor: Theme.subtle
                icon: auxItem.item.icon || "lightbulb"
                label: auxItem.item.name || ""
                value: auxItem.item.value || 0
                muted: (auxItem.item.current || 0) <= 0
                iconInteractive: true
                valueText: (auxItem.item.current || 0) <= 0 ? "Off" : ((auxItem.item.percent || 0) + "%")
                onMoved: newValue => BrightnessService.setAuxBrightness(auxItem.item.id, newValue)
                onIconClicked: BrightnessService.toggleAuxLight(auxItem.item.id)
              }
            }
          }
        }
      }
    }
  }
}
