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
  readonly property real iconSize: UserInterface.size(winW, winH, "bodyWide")
  readonly property real labelFontSize: UserInterface.size(winW, winH, "bodyCompact")
  readonly property real subLabelFontSize: UserInterface.size(winW, winH, "labelMedium")
  readonly property real deviceRowHeight: UserInterface.size(winW, winH, "headlineMedium")

  ColumnLayout {
    anchors {
      fill: parent
      margins: audioRoot.layoutSpace
    }
    spacing: audioRoot.sectionSpace

    Header {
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

        EmptyState {
          visible: AudioService.sinks.length === 0
          Layout.fillWidth: true
          winW: audioRoot.winW
          winH: audioRoot.winH
          icon: "volume_off"
          title: "No audio output devices found"
          titleSize: audioRoot.labelFontSize
          titleColor: Theme.muted
        }

        AnimatedListView {
          animationsEnabled: QuickSettingsService.isOpen
          id: sinkList
          visible: AudioService.sinks.length > 0
          Layout.fillWidth: true
          Layout.preferredHeight: contentHeight
          interactive: false
          spacing: audioRoot.gutterSpace

          Behavior on Layout.preferredHeight {
            EffectAnimation {}
          }
          model: ScriptModel {
            values: AudioService.sinks
            objectProp: "id"
          }

          delegate: InteractiveSurface {
            id: sinkRow
            required property var modelData
            readonly property bool isActive: AudioService.defaultSink !== null && modelData.id === AudioService.defaultSink.id

            width: sinkList.width
            height: audioRoot.deviceRowHeight
            radius: UserInterface.baseRadius
            color: isActive ? Theme.primaryTint : Theme.surfaceBackdrop
            hoverColor: Theme.subtleTint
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
                text: sinkRow.modelData.icon || AudioService.sinkIconFor(sinkRow.modelData.name)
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

        SliderCard {
          visible: AudioService.defaultSource !== null
          Layout.fillWidth: true
          winW: audioRoot.winW
          winH: audioRoot.winH
          icon: AudioService.sourceIconName
          label: "Microphone"
          value: AudioService.sourceVolume
          muted: AudioService.sourceMuted
          iconInteractive: true
          valueText: AudioService.sourceMuted ? "Muted" : (AudioService.sourceVolumePercent + "%")
          onMoved: newValue => AudioService.setSourceVolume(newValue)
          onIconClicked: AudioService.toggleSourceMute()
        }

        EmptyState {
          visible: AudioService.sources.length === 0
          Layout.fillWidth: true
          winW: audioRoot.winW
          winH: audioRoot.winH
          icon: "mic_off"
          title: "No microphones found"
          titleSize: audioRoot.labelFontSize
          titleColor: Theme.muted
        }

        AnimatedListView {
          animationsEnabled: QuickSettingsService.isOpen
          id: sourceList
          visible: AudioService.sources.length > 0
          Layout.fillWidth: true
          Layout.preferredHeight: contentHeight
          interactive: false
          spacing: audioRoot.gutterSpace

          Behavior on Layout.preferredHeight {
            EffectAnimation {}
          }
          model: ScriptModel {
            values: AudioService.sources
            objectProp: "id"
          }

          delegate: InteractiveSurface {
            id: sourceRow
            required property var modelData
            readonly property bool isActive: AudioService.defaultSource !== null && modelData.id === AudioService.defaultSource.id

            width: sourceList.width
            height: audioRoot.deviceRowHeight
            radius: UserInterface.baseRadius
            color: isActive ? Theme.primaryTint : Theme.surfaceBackdrop
            hoverColor: Theme.subtleTint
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
                text: sourceRow.modelData.icon || AudioService.sourceIconFor(sourceRow.modelData.name)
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
          color: Theme.surfaceBackdrop

          Behavior on implicitHeight {
            EffectAnimation {}
          }

          AnimatedListView {
          animationsEnabled: QuickSettingsService.isOpen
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

            delegate: ColumnLayout {
              id: streamItem
              required property var modelData
              readonly property var liveNode: AudioService.findNodeById(AudioService.streamNodes, modelData.id)
              readonly property real streamVolume: (liveNode && liveNode.audio) ? Math.max(0.0, Math.min(1.0, liveNode.audio.volume)) : modelData.volume
              readonly property int streamPercent: Math.round(streamVolume * 100)
              readonly property bool streamMuted: (liveNode && liveNode.audio) ? Boolean(liveNode.audio.muted) : modelData.muted

              width: streamList.width
              spacing: audioRoot.gutterSpace

              SliderCard {
                Layout.fillWidth: true
                winW: audioRoot.winW
                winH: audioRoot.winH
                icon: (streamItem.streamMuted || streamItem.streamPercent === 0) ? "volume_off" : "volume_up"
                label: streamItem.modelData.name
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

