pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services
import qs.configs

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

