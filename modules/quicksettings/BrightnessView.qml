pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services
import qs.configs

Item {
  id: brightnessRoot
  property real winW: 0
  property real winH: 0

  readonly property real layoutSpace: UserInterface.space(winW, winH, "layout")
  readonly property real sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property real gutterSpace: UserInterface.space(winW, winH, "gutter")
  readonly property real iconSize: UserInterface.size(winW, winH, "bodyWide")
  readonly property real labelFontSize: UserInterface.size(winW, winH, "bodyCompact")
  readonly property real subLabelFontSize: UserInterface.size(winW, winH, "labelMedium")
  readonly property real actionSize: UserInterface.size(winW, winH, "titleLarge")
  readonly property real sliderRowHeight: UserInterface.size(winW, winH, "headlineMedium")

  ColumnLayout {
    anchors {
      fill: parent
      margins: brightnessRoot.layoutSpace
    }
    spacing: brightnessRoot.sectionSpace

    Header {
      winW: brightnessRoot.winW
      winH: brightnessRoot.winH
      title: "Brightness"
      titleRole: "bodyLarge"
      onBackClicked: QuickSettingsService.closePopups()

      IconButton {
        winW: brightnessRoot.winW
        winH: brightnessRoot.winH
        icon: "refresh"
        buttonSize: brightnessRoot.actionSize
        iconSize: brightnessRoot.iconSize
        backgroundColor: Theme.surfaceBackdrop
        loading: BrightnessService.ddcScanning
        onClicked: BrightnessService.refreshAll()
      }
    }

    Flickable {
      Layout.fillWidth: true
      Layout.fillHeight: true
      contentWidth: width
      contentHeight: brightnessContent.implicitHeight
      clip: true

      SmoothScroll {}

      ColumnLayout {
        id: brightnessContent
        width: parent.width
        spacing: brightnessRoot.sectionSpace

        Text {
          visible: BrightnessService.available
          Layout.fillWidth: true
          text: "DISPLAY"
          font.family: UserInterface.textFont
          font.pixelSize: brightnessRoot.subLabelFontSize
          font.weight: Font.Bold
          font.letterSpacing: 0.5
          color: Theme.muted
        }

        SliderCard {
          visible: BrightnessService.available
          Layout.fillWidth: true
          winW: brightnessRoot.winW
          winH: brightnessRoot.winH
          icon: BrightnessService.iconName
          label: "Brightness"
          value: BrightnessService.brightness
          iconInteractive: false
          valueText: BrightnessService.brightnessPercent + "%"
          onMoved: newValue => BrightnessService.setBrightness(newValue)
        }

        Text {
          visible: BrightnessService.externalDisplays.length > 0
          Layout.fillWidth: true
          Layout.topMargin: brightnessRoot.gutterSpace
          text: "EXTERNAL MONITORS"
          font.family: UserInterface.textFont
          font.pixelSize: brightnessRoot.subLabelFontSize
          font.weight: Font.Bold
          font.letterSpacing: 0.5
          color: Theme.muted
        }

        Repeater {
          model: BrightnessService.externalDisplays

          delegate: SliderCard {
            required property var modelData
            Layout.fillWidth: true
            winW: brightnessRoot.winW
            winH: brightnessRoot.winH
            icon: "monitor"
            label: modelData.name
            value: modelData.value
            iconInteractive: false
            valueText: modelData.percent + "%"
            onMoved: newValue => BrightnessService.setExternalBrightness(modelData.bus, newValue)
          }
        }

        Text {
          visible: BrightnessService.auxLights.length > 0
          Layout.fillWidth: true
          Layout.topMargin: brightnessRoot.gutterSpace
          text: "LIGHTS"
          font.family: UserInterface.textFont
          font.pixelSize: brightnessRoot.subLabelFontSize
          font.weight: Font.Bold
          font.letterSpacing: 0.5
          color: Theme.muted
        }

        Repeater {
          model: BrightnessService.auxLights

          delegate: Item {
            id: auxDelegate
            required property var modelData

            Layout.fillWidth: true
            implicitHeight: auxDelegate.modelData.isBinary ? auxToggleRow.implicitHeight : auxSliderCol.implicitHeight

            InteractiveSurface {
              id: auxToggleRow
              visible: auxDelegate.modelData.isBinary
              anchors.left: parent.left
              anchors.right: parent.right
              implicitHeight: brightnessRoot.sliderRowHeight
              radius: UserInterface.baseRadius
              color: auxDelegate.modelData.current > 0 ? Theme.primaryTint : Theme.surfaceBackdrop
              hoverColor: Theme.subtleTint
              showHover: auxDelegate.modelData.current <= 0
              rippleColor: Theme.primary
              pressedScale: 0.98
              onClicked: BrightnessService.toggleAuxLight(auxDelegate.modelData.id)

              readonly property color fgColor: auxDelegate.modelData.current > 0 ? Theme.primary : Theme.text
              readonly property color subColor: auxDelegate.modelData.current > 0 ? Theme.primary : Theme.muted

              RowLayout {
                anchors {
                  fill: parent
                  leftMargin: brightnessRoot.sectionSpace
                  rightMargin: brightnessRoot.sectionSpace
                }
                spacing: brightnessRoot.sectionSpace

                Text {
                  text: auxDelegate.modelData.icon
                  font.family: UserInterface.iconFont
                  font.pixelSize: brightnessRoot.iconSize
                  color: auxToggleRow.fgColor
                }

                Text {
                  Layout.fillWidth: true
                  text: auxDelegate.modelData.name
                  elide: Text.ElideRight
                  font.family: UserInterface.textFont
                  font.pixelSize: brightnessRoot.labelFontSize
                  font.weight: Font.DemiBold
                  color: auxToggleRow.fgColor
                }

                Text {
                  text: auxDelegate.modelData.current > 0 ? "On" : "Off"
                  font.family: UserInterface.textFont
                  font.pixelSize: brightnessRoot.subLabelFontSize
                  font.weight: Font.DemiBold
                  color: auxToggleRow.subColor
                }
              }
            }

            ColumnLayout {
              id: auxSliderCol
              visible: !auxDelegate.modelData.isBinary
              anchors.left: parent.left
              anchors.right: parent.right
              spacing: brightnessRoot.gutterSpace

              SliderCard {
                Layout.fillWidth: true
                winW: brightnessRoot.winW
                winH: brightnessRoot.winH
                icon: auxDelegate.modelData.icon
                label: auxDelegate.modelData.name
                value: auxDelegate.modelData.value
                muted: auxDelegate.modelData.current <= 0
                iconInteractive: true
                valueText: auxDelegate.modelData.current <= 0 ? "Off" : (auxDelegate.modelData.percent + "%")
                onMoved: newValue => BrightnessService.setAuxBrightness(auxDelegate.modelData.id, newValue)
                onIconClicked: BrightnessService.toggleAuxLight(auxDelegate.modelData.id)
              }
            }
          }
        }
      }
    }
  }
}
