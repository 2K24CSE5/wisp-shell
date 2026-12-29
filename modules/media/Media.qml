pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.components
import qs.services
import qs.configs

Modal {
  id: mediaModal
  namespace: "wisp-media"
  open: MediaService.isOpen
  needsKeyboard: true
  anchoredToRect: MediaService.anchorRect.width > 0
  anchorRect: MediaService.anchorRect
  anchorAbove: WidgetsService.widgetsAtTop
  cardWidthFor: (w, h) => UserInterface.size(w, h, "mediaWidth")
  cardHeightFor: (w, h) => 0
  onDismissed: MediaService.close()

  Item {
    id: root

    property real winW: 0
    property real winH: 0

    readonly property int layoutSpace: UserInterface.space(winW, winH, "layout")
    readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
    readonly property int gutterSpace: UserInterface.space(winW, winH, "gutter")

    readonly property int titleFontSize: UserInterface.size(winW, winH, "titleSmall")
    readonly property int artistFontSize: UserInterface.size(winW, winH, "bodySmall")
    readonly property int subLabelFontSize: UserInterface.size(winW, winH, "labelLarge")
    readonly property int iconSize: UserInterface.size(winW, winH, "bodyLarge")
    readonly property int controlSize: UserInterface.size(winW, winH, "headlineCompact")
    readonly property int trackHeight: UserInterface.size(winW, winH, "labelLarge")
    readonly property int artSize: UserInterface.size(winW, winH, "mediaThumbnail")

    readonly property int activePlayerIndex: {
      const opts = MediaService.playerOptions;
      const key = MediaService.activePlayerKey;
      for (let i = 0; i < opts.length; i++) {
        if (opts[i].value === key)
          return i;
      }
      return -1;
    }

    property string lastPlayerKey: ""
    property int lastPlayerIndex: -1
    property int playerDirection: 1
    property bool switchingPlayer: false

    Component.onCompleted: {
      lastPlayerKey = MediaService.activePlayerKey;
      lastPlayerIndex = activePlayerIndex;
    }

    Timer {
      id: switchAnimTimer
      interval: Motion.durationMedium + Motion.durationMicro
      onTriggered: root.switchingPlayer = false
    }

    Connections {
      target: MediaService
      function onActivePlayerKeyChanged() {
        const nextKey = MediaService.activePlayerKey;
        if (nextKey === root.lastPlayerKey)
          return;
        const nextIdx = root.activePlayerIndex;
        if (nextIdx >= 0 && root.lastPlayerIndex >= 0 && nextIdx !== root.lastPlayerIndex)
          root.playerDirection = nextIdx > root.lastPlayerIndex ? 1 : -1;
        root.lastPlayerKey = nextKey;
        root.lastPlayerIndex = nextIdx;
        if (!mediaModal.open)
          return;
        root.switchingPlayer = true;
        switchAnimTimer.restart();
        playerSwapAnim.restart();
      }
    }

    ParallelAnimation {
      id: playerSwapAnim

      NumberAnimation {
        targets: [playerContentRow, seekRow]
        property: "opacity"
        from: 0.0
        to: 1.0
        duration: Motion.durationShort
        easing.type: Easing.OutCubic
      }

      NumberAnimation {
        targets: [contentTranslate, seekTranslate]
        property: "x"
        from: root.playerDirection * root.layoutSpace
        to: 0
        duration: Motion.durationShort
        easing.type: Easing.OutCubic
      }
    }

    implicitHeight: bodyLayout.implicitHeight + (layoutSpace * 2)

    ColumnLayout {
      id: bodyLayout
      anchors {
        left: parent.left
        right: parent.right
        top: parent.top
        margins: root.layoutSpace
      }
      spacing: root.sectionSpace * 2

      SegmentedControl {
        visible: MediaService.playerOptions.length > 0
        Layout.alignment: Qt.AlignHCenter
        Layout.fillWidth: MediaService.playerOptions.length > 1
        winW: root.winW
        winH: root.winH
        fillWidth: MediaService.playerOptions.length > 1
        options: MediaService.playerOptions
        value: MediaService.activePlayerKey
        onSelected: nextValue => MediaService.selectPlayer(String(nextValue))
      }

      RowLayout {
        id: playerContentRow
        Layout.fillWidth: true
        Layout.topMargin: root.gutterSpace
        Layout.bottomMargin: root.gutterSpace
        spacing: root.layoutSpace
        transform: Translate {
          id: contentTranslate
        }

        ColumnLayout {
          Layout.fillWidth: true
          Layout.alignment: Qt.AlignVCenter
          spacing: root.gutterSpace * 2

          Text {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignLeft
            text: MediaService.title
            font.family: UserInterface.textFont
            font.pixelSize: root.titleFontSize
            font.weight: Font.DemiBold
            lineHeight: 1.15
            color: Theme.text
            elide: Text.ElideRight
            maximumLineCount: 2
            wrapMode: Text.WordWrap
          }

          Text {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignLeft
            text: MediaService.artist
            font.family: UserInterface.textFont
            font.pixelSize: root.artistFontSize
            font.weight: Font.Normal
            color: Theme.muted
            elide: Text.ElideRight
            maximumLineCount: 1
          }
        }

        ClippingRectangle {
          id: artFrame
          Layout.preferredWidth: root.artSize
          Layout.preferredHeight: root.artSize
          Layout.minimumWidth: root.artSize
          Layout.minimumHeight: root.artSize
          Layout.maximumWidth: root.artSize
          Layout.maximumHeight: root.artSize
          Layout.alignment: Qt.AlignVCenter
          radius: UserInterface.baseRadius
          color: Theme.surface

          Image {
            id: artImg
            anchors.fill: parent
            source: MediaService.artUrl
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: true
            smooth: true
            mipmap: true
            visible: MediaService.artUrl.length > 0 && status === Image.Ready
            onStatusChanged: {
              if (status === Image.Error && !MediaService.useRawArtFallback)
                MediaService.useRawArtFallback = true;
            }
          }

          Text {
            anchors.centerIn: parent
            visible: !artImg.visible
            text: "music_note"
            font.family: UserInterface.iconFont
            font.pixelSize: UserInterface.size(root.winW, root.winH, "displayHero")
            color: Theme.muted
          }
        }
      }

      RowLayout {
        id: seekRow
        Layout.fillWidth: true
        spacing: root.sectionSpace
        transform: Translate {
          id: seekTranslate
        }

        Item {
          id: seekTrack
          Layout.fillWidth: true
          Layout.alignment: Qt.AlignVCenter
          Layout.preferredHeight: Math.max(root.trackHeight, root.iconSize)

          property real animValue: MediaService.progress
          readonly property real effectiveGap: (animValue > 0.001 && animValue < 0.999) ? (root.gutterSpace * 2) : 0
          readonly property real fillWidth: width * animValue

          Behavior on animValue {
            NumberAnimation {
              duration: Motion.durationMicro
              easing.type: Easing.OutCubic
            }
          }

          Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            x: 0
            width: Math.max(0, seekTrack.fillWidth - (seekTrack.effectiveGap * 0.5))
            height: root.trackHeight
            radius: height * 0.5
            visible: width > 1
            color: MediaService.hasPlayer ? Theme.primary : Theme.subtle
          }

          Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            x: Math.min(seekTrack.width, seekTrack.fillWidth + (seekTrack.effectiveGap * 0.5))
            width: Math.max(0, seekTrack.width - x)
            height: root.trackHeight
            radius: height * 0.5
            visible: width > 1
            color: Theme.overlay
          }

          MouseArea {
            anchors.fill: parent
            enabled: MediaService.canSeek
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: mouse => MediaService.seek(mouse.x / Math.max(1, seekTrack.width))
          }
        }

        Text {
          Layout.alignment: Qt.AlignVCenter
          Layout.preferredHeight: seekTrack.height
          verticalAlignment: Text.AlignVCenter
          lineHeight: 1.0
          text: MediaService.positionText + " / " + MediaService.lengthText
          font.family: UserInterface.textFont
          font.pixelSize: root.subLabelFontSize
          font.weight: Font.Medium
          font.features: ({
              "tnum": 1
            })
          color: Theme.muted
        }
      }

      Item {
        id: controlsRow
        Layout.fillWidth: true
        Layout.preferredHeight: root.controlSize

        readonly property bool showShuffle: MediaService.canShuffle
        readonly property bool showRepeat: MediaService.canRepeat
        readonly property bool hasExtraControls: showShuffle || showRepeat
        property real centerMix: hasExtraControls ? 0.0 : 1.0

        Behavior on centerMix {
          enabled: root.switchingPlayer
          SpatialAnimation {
            duration: Motion.durationMedium
          }
        }

        RowLayout {
          id: transportGroup
          anchors.verticalCenter: parent.verticalCenter
          spacing: root.gutterSpace
          x: Math.round((controlsRow.width - width) * 0.5 * controlsRow.centerMix)

          IconButton {
            Layout.preferredWidth: root.controlSize
            Layout.preferredHeight: root.controlSize
            winW: root.winW
            winH: root.winH
            icon: "skip_previous"
            buttonSize: root.controlSize
            iconSize: root.iconSize
            topLeftRadius: UserInterface.baseRadius
            bottomLeftRadius: UserInterface.baseRadius
            topRightRadius: UserInterface.innerRadius
            bottomRightRadius: UserInterface.innerRadius
            backgroundColor: Theme.surface
            inactiveHoverColor: Theme.overlay
            interactive: true
            onClicked: MediaService.previous()
          }

          IconButton {
            Layout.preferredWidth: root.controlSize
            Layout.preferredHeight: root.controlSize
            winW: root.winW
            winH: root.winH
            icon: MediaService.isPlaying ? "pause" : "play_arrow"
            buttonSize: root.controlSize
            iconSize: root.iconSize
            radius: UserInterface.innerRadius
            active: true
            activeColor: Theme.primary
            activeHoverColor: Qt.lighter(Theme.primary, 1.1)
            activeIconColor: Theme.background
            backgroundColor: Theme.surface
            inactiveHoverColor: Theme.overlay
            interactive: true
            onClicked: MediaService.togglePlay()
          }

          IconButton {
            Layout.preferredWidth: root.controlSize
            Layout.preferredHeight: root.controlSize
            winW: root.winW
            winH: root.winH
            icon: "skip_next"
            buttonSize: root.controlSize
            iconSize: root.iconSize
            topLeftRadius: UserInterface.innerRadius
            bottomLeftRadius: UserInterface.innerRadius
            topRightRadius: UserInterface.baseRadius
            bottomRightRadius: UserInterface.baseRadius
            backgroundColor: Theme.surface
            inactiveHoverColor: Theme.overlay
            interactive: true
            onClicked: MediaService.next()
          }
        }

        RowLayout {
          id: extraGroup
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          spacing: root.gutterSpace
          opacity: controlsRow.hasExtraControls ? 1.0 : 0.0
          scale: controlsRow.hasExtraControls ? 1.0 : 0.9
          transformOrigin: Item.Right
          enabled: controlsRow.hasExtraControls
          visible: opacity > 0.01

          Behavior on opacity {
            enabled: root.switchingPlayer
            EffectAnimation {
              duration: Motion.durationShort
            }
          }

          Behavior on scale {
            enabled: root.switchingPlayer
            SpatialAnimation {
              duration: Motion.durationMedium
            }
          }

          IconButton {
            visible: controlsRow.showShuffle
            Layout.preferredWidth: root.controlSize
            Layout.preferredHeight: root.controlSize
            winW: root.winW
            winH: root.winH
            icon: "shuffle"
            buttonSize: root.controlSize
            iconSize: root.iconSize
            topLeftRadius: UserInterface.baseRadius
            bottomLeftRadius: UserInterface.baseRadius
            topRightRadius: controlsRow.showRepeat ? UserInterface.innerRadius : UserInterface.baseRadius
            bottomRightRadius: controlsRow.showRepeat ? UserInterface.innerRadius : UserInterface.baseRadius
            active: MediaService.shuffle
            activeColor: Theme.primary
            activeHoverColor: Qt.lighter(Theme.primary, 1.1)
            activeIconColor: Theme.background
            backgroundColor: Theme.surface
            inactiveHoverColor: Theme.overlay
            interactive: true
            onClicked: MediaService.toggleShuffle()
          }

          IconButton {
            visible: controlsRow.showRepeat
            Layout.preferredWidth: root.controlSize
            Layout.preferredHeight: root.controlSize
            winW: root.winW
            winH: root.winH
            icon: MediaService.loopStatus === "track" ? "repeat_one" : "repeat"
            buttonSize: root.controlSize
            iconSize: root.iconSize
            topLeftRadius: controlsRow.showShuffle ? UserInterface.innerRadius : UserInterface.baseRadius
            bottomLeftRadius: controlsRow.showShuffle ? UserInterface.innerRadius : UserInterface.baseRadius
            topRightRadius: UserInterface.baseRadius
            bottomRightRadius: UserInterface.baseRadius
            active: MediaService.loopStatus !== "none"
            activeColor: Theme.primary
            activeHoverColor: Qt.lighter(Theme.primary, 1.1)
            activeIconColor: Theme.background
            backgroundColor: Theme.surface
            inactiveHoverColor: Theme.overlay
            interactive: true
            onClicked: MediaService.cycleRepeat()
          }
        }
      }
    }
  }
}
