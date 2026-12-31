pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.configs
import qs.services
import qs.components

Item {
  id: root

  property real winW: 0
  property real winH: 0

  readonly property int layoutSpace: UserInterface.space(winW, winH, "layout")
  readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property int gutterSpace: UserInterface.space(winW, winH, "gutter")
  readonly property int iconSize: UserInterface.size(winW, winH, "bodyLarge")
  readonly property int actionButtonSize: UserInterface.size(winW, winH, "titleLarge")
  readonly property int rowHeight: UserInterface.size(winW, winH, "displaySmall")
  readonly property int labelFontSize: UserInterface.size(winW, winH, "bodyCompact")
  readonly property int subLabelFontSize: UserInterface.size(winW, winH, "labelMedium")
  readonly property int sliderWidth: Math.max(140, Math.min(220, Math.round(winW * 0.14)))
  readonly property int sliderHeight: UserInterface.size(winW, winH, "bodyMedium")

  Component.onCompleted: AudioService.refreshAvailability()

  component InlineSliderRow: SettingsRow {
    id: sRow
    property real value: 0.0
    property real maxValue: 1.0
    property bool muted: false
    property string buttonIcon: sRow.icon
    property string valueText: muted ? "Muted" : (Math.round(clampedValue * 100) + "%")

    signal moved(real newValue)
    signal iconClicked

    readonly property real clampedValue: Math.max(0.0, Math.min(maxValue, value))
    readonly property real normalizedValue: maxValue > 0 ? Math.max(0.0, Math.min(1.0, clampedValue / maxValue)) : 0.0

    winW: root.winW
    winH: root.winH
    height: root.rowHeight

    RowLayout {
      spacing: root.sectionSpace

      Text {
        Layout.preferredWidth: UserInterface.size(root.winW, root.winH, "titleLarge")
        horizontalAlignment: Text.AlignRight
        text: sRow.valueText
        font.family: UserInterface.textFont
        font.pixelSize: root.subLabelFontSize
        font.weight: Font.DemiBold
        color: sRow.muted ? Theme.muted : Theme.text
      }

      CapsuleBar {
        id: bar
        Layout.preferredWidth: root.sliderWidth
        Layout.preferredHeight: root.sliderHeight
        value: sRow.normalizedValue
        gap: root.gutterSpace
        fillColor: sRow.muted ? Theme.subtle : Theme.primary
        trackColor: Theme.overlay
        animate: !dragArea.pressed

        function emitFromX(xPos: real): void {
          const ratio = Math.max(0.0, Math.min(1.0, xPos / Math.max(1, bar.width)));
          sRow.moved(ratio * sRow.maxValue);
        }

        MouseArea {
          id: dragArea
          anchors.fill: parent
          anchors.topMargin: -root.gutterSpace
          anchors.bottomMargin: -root.gutterSpace
          cursorShape: Qt.PointingHandCursor
          property real wheelAccum: 0

          onPressed: mouse => bar.emitFromX(mouse.x)
          onPositionChanged: mouse => {
            if (pressed)
              bar.emitFromX(mouse.x);
          }
          onWheel: wheel => {
            wheel.accepted = true;
            const dy = wheel.angleDelta.y;
            if (dy === 0)
              return;
            if (wheelAccum * dy < 0)
              wheelAccum = 0;
            wheelAccum += dy;
            const notches = Math.trunc(wheelAccum / 120);
            if (notches === 0)
              return;
            wheelAccum -= notches * 120;
            const next = Math.max(0.0, Math.min(sRow.maxValue, Math.round((sRow.clampedValue + notches * 0.05) * 20) / 20));
            if (next !== sRow.clampedValue)
              sRow.moved(next);
          }
        }
      }

      IconButton {
        Layout.preferredWidth: root.actionButtonSize
        Layout.preferredHeight: root.actionButtonSize
        winW: root.winW
        winH: root.winH
        icon: sRow.buttonIcon
        buttonSize: root.actionButtonSize
        iconSize: UserInterface.size(root.winW, root.winH, "bodyMedium")
        backgroundColor: Theme.overlay
        inactiveHoverColor: sRow.muted ? Theme.mutedTint : Theme.subtleTint
        iconColor: sRow.muted ? Theme.muted : Theme.text
        onClicked: sRow.iconClicked()
      }
    }
  }

  Flickable {
    id: audioFlick
    anchors.fill: parent
    contentWidth: width
    contentHeight: sectionsColumn.implicitHeight
    clip: true

    SmoothScroll {
      view: audioFlick
    }

    ColumnLayout {
      id: sectionsColumn
      width: audioFlick.width
      spacing: root.layoutSpace

      SettingsSection {
        Layout.fillWidth: true
        winW: root.winW
        winH: root.winH
        icon: "volume_up"
        title: "Output"

        SettingsRow {
          visible: AudioService.defaultSink !== null
          winW: root.winW
          winH: root.winH
          icon: "trending_up"
          title: "Volume Boost"
          subtitle: "Allow output volume up to 150%"

          Toggle {
            winW: root.winW
            winH: root.winH
            leftText: "Off"
            rightText: "On"
            checked: Config.volumeBoost
            onToggled: AudioService.toggleVolumeBoost()
          }
        }

        InlineSliderRow {
          visible: AudioService.defaultSink !== null
          Layout.fillWidth: true
          icon: "volume_up"
          buttonIcon: AudioService.iconName
          title: "Volume"
          subtitle: "System output volume"
          value: AudioService.volume
          maxValue: AudioService.maxVolume
          muted: AudioService.muted
          onMoved: newValue => AudioService.setVolume(newValue)
          onIconClicked: AudioService.toggleMute()
        }

        EmptyState {
          visible: AudioService.sinks.length === 0
          Layout.fillWidth: true
          Layout.topMargin: root.sectionSpace
          Layout.bottomMargin: root.sectionSpace
          winW: root.winW
          winH: root.winH
          title: "No output devices found"
          titleSize: root.labelFontSize
          titleColor: Theme.muted
        }

        AnimatedListView {
          id: sinkList
          visible: AudioService.sinks.length > 0
          animationsEnabled: SettingsService.isOpen
          Layout.fillWidth: true
          Layout.preferredHeight: contentHeight
          interactive: false
          clip: false
          spacing: root.gutterSpace
          model: ScriptModel {
            values: AudioService.sinks
            objectProp: "id"
          }

          delegate: Item {
            id: sinkItem
            required property var modelData
            readonly property bool isActive: AudioService.defaultSink !== null && modelData.id === AudioService.defaultSink.id

            width: sinkList.width
            height: root.rowHeight

            InteractiveSurface {
              anchors {
                fill: parent
                leftMargin: -root.sectionSpace
                rightMargin: -root.sectionSpace
              }
              radius: UserInterface.baseRadius
              color: "transparent"
              hoverColor: Theme.subtleTint
              interactive: !sinkItem.isActive
              rippleColor: Theme.primary
              pressedScale: 0.99
              onClicked: AudioService.setDefaultSink(sinkItem.modelData.id)

              SettingsRow {
                anchors {
                  fill: parent
                  leftMargin: root.sectionSpace
                  rightMargin: root.sectionSpace
                }
                winW: root.winW
                winH: root.winH
                icon: sinkItem.modelData.icon || AudioService.sinkIconFor(sinkItem.modelData.name)
                title: sinkItem.modelData.name
                subtitle: sinkItem.isActive ? "Active" : "Available"
                subtitleColor: sinkItem.isActive ? Theme.primary : Theme.muted

                Text {
                  text: sinkItem.isActive ? "check_circle" : "radio_button_unchecked"
                  font.family: UserInterface.iconFont
                  font.pixelSize: root.iconSize
                  color: sinkItem.isActive ? Theme.primary : Theme.muted
                  scale: sinkItem.isActive ? 1.0 : 0.9

                  Behavior on scale {
                    SpatialAnimation {}
                  }
                }
              }
            }
          }
        }
      }

      SettingsSection {
        Layout.fillWidth: true
        winW: root.winW
        winH: root.winH
        icon: "mic"
        title: "Input"

        InlineSliderRow {
          visible: AudioService.defaultSource !== null
          Layout.fillWidth: true
          icon: "mic"
          buttonIcon: AudioService.sourceIconName
          title: "Microphone"
          subtitle: "System input volume"
          value: AudioService.sourceVolume
          muted: AudioService.sourceMuted
          onMoved: newValue => AudioService.setSourceVolume(newValue)
          onIconClicked: AudioService.toggleSourceMute()
        }

        EmptyState {
          visible: AudioService.sources.length === 0
          Layout.fillWidth: true
          Layout.topMargin: root.sectionSpace
          Layout.bottomMargin: root.sectionSpace
          winW: root.winW
          winH: root.winH
          title: "No input devices found"
          titleSize: root.labelFontSize
          titleColor: Theme.muted
        }

        AnimatedListView {
          id: sourceList
          visible: AudioService.sources.length > 0
          animationsEnabled: SettingsService.isOpen
          Layout.fillWidth: true
          Layout.preferredHeight: contentHeight
          interactive: false
          clip: false
          spacing: root.gutterSpace
          model: ScriptModel {
            values: AudioService.sources
            objectProp: "id"
          }

          delegate: Item {
            id: sourceItem
            required property var modelData
            readonly property bool isActive: AudioService.defaultSource !== null && modelData.id === AudioService.defaultSource.id

            width: sourceList.width
            height: root.rowHeight

            InteractiveSurface {
              anchors {
                fill: parent
                leftMargin: -root.sectionSpace
                rightMargin: -root.sectionSpace
              }
              radius: UserInterface.baseRadius
              color: "transparent"
              hoverColor: Theme.subtleTint
              interactive: !sourceItem.isActive
              rippleColor: Theme.primary
              pressedScale: 0.99
              onClicked: AudioService.setDefaultSource(sourceItem.modelData.id)

              SettingsRow {
                anchors {
                  fill: parent
                  leftMargin: root.sectionSpace
                  rightMargin: root.sectionSpace
                }
                winW: root.winW
                winH: root.winH
                icon: sourceItem.modelData.icon || AudioService.sourceIconFor(sourceItem.modelData.name)
                title: sourceItem.modelData.name
                subtitle: sourceItem.isActive ? "Active" : "Available"
                subtitleColor: sourceItem.isActive ? Theme.primary : Theme.muted

                Text {
                  text: sourceItem.isActive ? "check_circle" : "radio_button_unchecked"
                  font.family: UserInterface.iconFont
                  font.pixelSize: root.iconSize
                  color: sourceItem.isActive ? Theme.primary : Theme.muted
                  scale: sourceItem.isActive ? 1.0 : 0.9

                  Behavior on scale {
                    SpatialAnimation {}
                  }
                }
              }
            }
          }
        }
      }

      Item {
        id: appsSectionWrap
        readonly property bool shown: AudioService.appStreams.length > 0
        Layout.fillWidth: true
        Layout.preferredHeight: shown ? appsSection.implicitHeight : 0
        clip: true
        opacity: shown ? 1.0 : 0.0
        visible: opacity > 0.01

        Behavior on Layout.preferredHeight {
          SpatialAnimation {}
        }
        Behavior on opacity {
          EffectAnimation {}
        }

        SettingsSection {
          id: appsSection
          anchors.left: parent.left
          anchors.right: parent.right
          anchors.top: parent.top
          winW: root.winW
          winH: root.winH
          icon: "tune"
          title: "Applications"

          AnimatedListView {
            id: streamList
            animationsEnabled: SettingsService.isOpen
            Layout.fillWidth: true
            Layout.preferredHeight: contentHeight
            interactive: false
            clip: false
            spacing: root.gutterSpace
            model: ScriptModel {
              values: AudioService.appStreams
              objectProp: "id"
            }

            delegate: InlineSliderRow {
              id: streamItem
              required property var modelData
              readonly property var liveNode: AudioService.findNodeById(AudioService.streamNodes, modelData.id)
              readonly property real streamVolume: (liveNode && liveNode.audio) ? Math.max(0.0, Math.min(1.0, liveNode.audio.volume)) : modelData.volume
              readonly property int streamPercent: Math.round(streamVolume * 100)
              readonly property bool streamMuted: (liveNode && liveNode.audio) ? Boolean(liveNode.audio.muted) : modelData.muted

              width: streamList.width
              icon: (streamItem.streamMuted || streamItem.streamPercent === 0) ? "volume_off" : "volume_up"
              title: streamItem.modelData.name
              subtitle: streamItem.streamMuted ? "Muted" : "Playing"
              value: streamItem.streamVolume
              muted: streamItem.streamMuted
              onMoved: newValue => AudioService.setStreamVolume(streamItem.modelData.id, newValue)
              onIconClicked: AudioService.toggleStreamMute(streamItem.modelData.id)
            }
          }
        }
      }
    }
  }
}
