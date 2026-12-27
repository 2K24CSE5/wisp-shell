pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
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

    ViewHeader {
      winW: audioRoot.winW
      winH: audioRoot.winH
      title: "Audio"
      titleRole: "bodyLarge"
      onBackClicked: QuickSettingsService.closePopups()
    }

    Flickable {
      Layout.fillWidth: true
      Layout.fillHeight: true
      contentWidth: width
      contentHeight: audioContent.implicitHeight

      SmoothScroll {}

      ColumnLayout {
        id: audioContent
        width: parent.width
        spacing: audioRoot.sectionSpace

        Text {
          Layout.fillWidth: true
          Layout.topMargin: audioRoot.gutterSpace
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

        ListView {
          id: sinkList
          visible: AudioService.sinks.length > 0
          Layout.fillWidth: true
          Layout.preferredHeight: contentHeight
          interactive: false
          spacing: audioRoot.gutterSpace
          model: ScriptModel {
            values: AudioService.sinks
            objectProp: "id"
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

          delegate: InteractiveSurface {
            id: sinkRow
            required property var modelData
            readonly property bool isActive: AudioService.defaultSink !== null && modelData.id === AudioService.defaultSink.id

            width: sinkList.width
            height: UserInterface.size(audioRoot.winW, audioRoot.winH, "headlineMedium")
            radius: UserInterface.baseRadius
            color: isActive ? Theme.primaryTint : Theme.surface
            hoverColor: Theme.overlay
            showHover: !sinkRow.isActive
            rippleColor: Theme.primary
            pressedScale: 0.98
            onClicked: {
              if (!sinkRow.isActive)
                AudioService.setDefaultSink(sinkRow.modelData.id);
            }

            readonly property color fgColor: isActive ? Theme.primary : Theme.text
            readonly property color subColor: isActive ? Theme.primary : Theme.muted

            RowLayout {
              anchors {
                fill: parent
                leftMargin: audioRoot.sectionSpace
                rightMargin: audioRoot.sectionSpace
              }
              spacing: audioRoot.sectionSpace

              Text {
                text: AudioService.sinkIconFor(sinkRow.modelData.name)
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
                  visible: sinkRow.isActive
                  Layout.fillWidth: true
                  text: "Active"
                  font.family: UserInterface.textFont
                  font.pixelSize: audioRoot.subLabelFontSize
                  color: sinkRow.subColor
                  opacity: 0.85
                }
              }
            }
          }
        }

        Text {
          Layout.fillWidth: true
          Layout.topMargin: audioRoot.sectionSpace
          text: "INPUT"
          font.family: UserInterface.textFont
          font.pixelSize: audioRoot.subLabelFontSize
          font.weight: Font.Bold
          font.letterSpacing: 0.5
          color: Theme.muted
        }

        Rectangle {
          visible: AudioService.defaultSource !== null
          Layout.fillWidth: true
          implicitHeight: inputSlider.implicitHeight + (audioRoot.sectionSpace * 2)
          radius: UserInterface.baseRadius
          color: Theme.surface

          QuickSlider {
            id: inputSlider
            anchors {
              left: parent.left
              right: parent.right
              verticalCenter: parent.verticalCenter
              margins: audioRoot.sectionSpace
            }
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
        }

        Text {
          visible: AudioService.sources.length === 0
          Layout.fillWidth: true
          text: "No microphones found"
          font.family: UserInterface.textFont
          font.pixelSize: audioRoot.labelFontSize
          color: Theme.muted
        }

        ListView {
          id: sourceList
          visible: AudioService.sources.length > 0
          Layout.fillWidth: true
          Layout.preferredHeight: contentHeight
          interactive: false
          spacing: audioRoot.gutterSpace
          model: ScriptModel {
            values: AudioService.sources
            objectProp: "id"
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

          delegate: InteractiveSurface {
            id: sourceRow
            required property var modelData
            readonly property bool isActive: AudioService.defaultSource !== null && modelData.id === AudioService.defaultSource.id

            width: sourceList.width
            height: UserInterface.size(audioRoot.winW, audioRoot.winH, "headlineMedium")
            radius: UserInterface.baseRadius
            color: isActive ? Theme.primaryTint : Theme.surface
            hoverColor: Theme.overlay
            showHover: !sourceRow.isActive
            rippleColor: Theme.primary
            pressedScale: 0.98
            onClicked: {
              if (!sourceRow.isActive)
                AudioService.setDefaultSource(sourceRow.modelData.id);
            }

            readonly property color fgColor: isActive ? Theme.primary : Theme.text
            readonly property color subColor: isActive ? Theme.primary : Theme.muted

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
                  visible: sourceRow.isActive
                  Layout.fillWidth: true
                  text: "Active"
                  font.family: UserInterface.textFont
                  font.pixelSize: audioRoot.subLabelFontSize
                  color: sourceRow.subColor
                  opacity: 0.85
                }
              }
            }
          }
        }

        Text {
          visible: AudioService.appStreams.length > 0
          Layout.fillWidth: true
          Layout.topMargin: audioRoot.sectionSpace
          text: "APPLICATIONS"
          font.family: UserInterface.textFont
          font.pixelSize: audioRoot.subLabelFontSize
          font.weight: Font.Bold
          font.letterSpacing: 0.5
          color: Theme.muted
        }

        Rectangle {
          visible: AudioService.appStreams.length > 0
          Layout.fillWidth: true
          implicitHeight: streamList.contentHeight + (audioRoot.sectionSpace * 2)
          radius: UserInterface.baseRadius
          color: Theme.surface

          ListView {
            id: streamList
            anchors {
              left: parent.left
              right: parent.right
              top: parent.top
              margins: audioRoot.sectionSpace
            }
            height: contentHeight
            interactive: false
            spacing: audioRoot.sectionSpace
            model: ScriptModel {
              values: AudioService.appStreams
              objectProp: "id"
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

            delegate: ColumnLayout {
              id: streamItem
              required property var modelData
              readonly property var liveNode: AudioService.findNodeById(AudioService.streamNodes, modelData.id)
              readonly property real streamVolume: (liveNode && liveNode.audio) ? Math.max(0.0, Math.min(1.0, liveNode.audio.volume)) : modelData.volume
              readonly property int streamPercent: Math.round(streamVolume * 100)
              readonly property bool streamMuted: (liveNode && liveNode.audio) ? Boolean(liveNode.audio.muted) : modelData.muted

              width: streamList.width
              spacing: audioRoot.gutterSpace

              Text {
                Layout.fillWidth: true
                text: streamItem.modelData.name
                elide: Text.ElideRight
                font.family: UserInterface.textFont
                font.pixelSize: audioRoot.subLabelFontSize
                font.weight: Font.DemiBold
                color: Theme.text
              }

              QuickSlider {
                Layout.fillWidth: true
                winW: audioRoot.winW
                winH: audioRoot.winH
                icon: (streamItem.streamMuted || streamItem.streamPercent === 0) ? "volume_off" : "volume_up"
                value: streamItem.streamVolume
                muted: streamItem.streamMuted
                iconInteractive: true
                valueText: streamItem.streamMuted ? "Muted" : (streamItem.streamPercent + "%")
                onMoved: newValue => AudioService.setStreamVolume(streamItem.modelData.id, newValue)
                onIconClicked: AudioService.toggleStreamMute(streamItem.modelData.id)
              }
            }
          }
        }
      }
    }
  }
}

