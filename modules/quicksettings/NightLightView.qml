pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services
import qs.configs

Item {
  id: nightLightRoot
  property real winW: 0
  property real winH: 0

  readonly property real layoutSpace: UserInterface.space(winW, winH, "layout")
  readonly property real sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property real gutterSpace: UserInterface.space(winW, winH, "gutter")
  readonly property real iconSize: UserInterface.size(winW, winH, "bodyWide")
  readonly property real labelFontSize: UserInterface.size(winW, winH, "bodyCompact")
  readonly property real subLabelFontSize: UserInterface.size(winW, winH, "labelMedium")

  ColumnLayout {
    anchors {
      fill: parent
      margins: nightLightRoot.layoutSpace
    }
    spacing: nightLightRoot.sectionSpace

    ViewHeader {
      winW: nightLightRoot.winW
      winH: nightLightRoot.winH
      title: "Night Light"
      titleRole: "bodyLarge"
      onBackClicked: QuickSettingsService.closePopups()
    }

    Flickable {
      Layout.fillWidth: true
      Layout.fillHeight: true
      contentWidth: width
      contentHeight: nightLightContent.implicitHeight
      clip: true

      SmoothScroll {}

      ColumnLayout {
        id: nightLightContent
        width: parent.width
        spacing: nightLightRoot.sectionSpace

        InteractiveSurface {
          id: nightLightToggle
          Layout.fillWidth: true
          Layout.preferredHeight: UserInterface.size(nightLightRoot.winW, nightLightRoot.winH, "headlineMedium")
          radius: UserInterface.baseRadius
          color: BrightnessService.nightLightEnabled ? Theme.primaryTint : Theme.surface
          hoverColor: Theme.overlay
          showHover: !BrightnessService.nightLightEnabled
          rippleColor: Theme.primary
          pressedScale: 0.98
          onClicked: BrightnessService.toggleNightLight()

          readonly property color fgColor: BrightnessService.nightLightEnabled ? Theme.primary : Theme.text
          readonly property color subColor: BrightnessService.nightLightEnabled ? Theme.primary : Theme.muted

          RowLayout {
            anchors {
              fill: parent
              leftMargin: nightLightRoot.sectionSpace
              rightMargin: nightLightRoot.sectionSpace
            }
            spacing: nightLightRoot.sectionSpace

            Text {
              text: "nightlight"
              font.family: UserInterface.iconFont
              font.pixelSize: nightLightRoot.iconSize
              color: nightLightToggle.fgColor
            }

            Text {
              Layout.fillWidth: true
              text: "Night Light"
              elide: Text.ElideRight
              font.family: UserInterface.textFont
              font.pixelSize: nightLightRoot.labelFontSize
              font.weight: Font.DemiBold
              color: nightLightToggle.fgColor
            }

            Text {
              text: BrightnessService.nightLightEnabled ? "On" : "Off"
              font.family: UserInterface.textFont
              font.pixelSize: nightLightRoot.subLabelFontSize
              font.weight: Font.DemiBold
              color: nightLightToggle.subColor
            }
          }
        }

        Text {
          Layout.fillWidth: true
          Layout.topMargin: nightLightRoot.gutterSpace
          text: "COLOR TEMPERATURE"
          font.family: UserInterface.textFont
          font.pixelSize: nightLightRoot.subLabelFontSize
          font.weight: Font.Bold
          font.letterSpacing: 0.5
          color: Theme.muted
        }

        QuickSlider {
          Layout.fillWidth: true
          winW: nightLightRoot.winW
          winH: nightLightRoot.winH
          icon: "device_thermostat"
          label: "Temperature"
          value: BrightnessService.nightLightRatio
          muted: !BrightnessService.nightLightEnabled
          iconInteractive: false
          valueText: BrightnessService.nightLightTemp + "K"
          onMoved: newValue => BrightnessService.setNightLightRatio(newValue)
        }
      }
    }
  }
}
