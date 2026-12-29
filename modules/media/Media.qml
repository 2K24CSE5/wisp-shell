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

        Item {
          Layout.fillWidth: true
          Layout.preferredHeight: root.artSize
          clip: true

          ColumnLayout {
            anchors {
              left: parent.left
              right: parent.right
              verticalCenter: parent.verticalCenter
            }
            spacing: root.gutterSpace * 2
            opacity: MediaService.lyricsOpen ? 0.0 : 1.0
            visible: opacity > 0.01

            Behavior on opacity {
              EffectAnimation {
                duration: Motion.durationShort
              }
            }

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

          Item {
            anchors.fill: parent
            opacity: MediaService.lyricsOpen ? 1.0 : 0.0
            visible: opacity > 0.01

            Behavior on opacity {
              EffectAnimation {
                duration: Motion.durationShort
              }
            }

            LoadingIndicator {
              anchors.centerIn: parent
              running: MediaService.lyricsLoading
              iconSize: root.iconSize
              color: Theme.primary
            }

            Text {
              anchors.centerIn: parent
              visible: !MediaService.lyricsLoading && MediaService.lyricsLines.length === 0
              text: "No lyrics found"
              font.family: UserInterface.textFont
              font.pixelSize: root.artistFontSize
              color: Theme.muted
            }

            ListView {
              id: lyricsList
              anchors {
                left: parent.left
                right: parent.right
                verticalCenter: parent.verticalCenter
              }
              height: Math.round(root.artSize * 0.62)
              visible: !MediaService.lyricsLoading && MediaService.lyricsLines.length > 0
              clip: true
              spacing: root.sectionSpace
              model: MediaService.displayedLyricsLines

              SmoothScroll {
                id: lyricsScroll
                view: lyricsList
              }

              NumberAnimation {
                id: autoScrollAnim
                target: lyricsList
                property: "contentY"
                duration: Motion.durationMedium
                easing.type: Easing.OutCubic
              }

              function scrollToActive(index): void {
                if (index < 0 || index >= count)
                  return;
                const item = itemAtIndex(index);
                if (!item) {
                  positionViewAtIndex(index, ListView.Center);
                  return;
                }
                const targetY = lyricsScroll.clampContentY(item.y - (height - item.height) * 0.5);
                lyricsScroll.stopMomentum();
                autoScrollAnim.stop();
                autoScrollAnim.from = contentY;
                autoScrollAnim.to = targetY;
                autoScrollAnim.start();
              }

              Connections {
                target: MediaService
                function onActiveLyricIndexChanged() {
                  if (MediaService.lyricsOpen && MediaService.activeLyricIndex >= 0)
                    lyricsList.scrollToActive(MediaService.activeLyricIndex);
                }
              }

              delegate: Text {
                id: lyricLine
                required property var modelData
                required property int index

                readonly property bool isCurrent: MediaService.lyricsSynced && index === MediaService.activeLyricIndex

                width: lyricsList.width
                text: modelData.text
                font.family: UserInterface.textFont
                font.pixelSize: isCurrent ? root.artistFontSize : root.subLabelFontSize
                font.weight: isCurrent ? Font.DemiBold : Font.Normal
                color: isCurrent ? Theme.text : Theme.muted
                opacity: isCurrent ? 1.0 : 0.7
                wrapMode: Text.WordWrap

                Behavior on color {
                  ColorAnimation {
                    duration: Motion.durationShort
                  }
                }

                Behavior on opacity {
                  EffectAnimation {
                    duration: Motion.durationShort
                  }
                }

                MouseArea {
                  anchors.fill: parent
                  enabled: MediaService.lyricsSynced && MediaService.canSeek && lyricLine.modelData.time >= 0
                  cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                  onClicked: MediaService.seekToTime(lyricLine.modelData.time)
                }
              }
            }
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
          text: MediaService.length > 0 ? (MediaService.positionText + " / " + MediaService.lengthText) : MediaService.positionText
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
        readonly property bool hasExtraControls: true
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
            topRightRadius: UserInterface.innerRadius
            bottomRightRadius: UserInterface.innerRadius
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
            topRightRadius: UserInterface.innerRadius
            bottomRightRadius: UserInterface.innerRadius
            active: MediaService.loopStatus !== "none"
            activeColor: Theme.primary
            activeHoverColor: Qt.lighter(Theme.primary, 1.1)
            activeIconColor: Theme.background
            backgroundColor: Theme.surface
            inactiveHoverColor: Theme.overlay
            interactive: true
            onClicked: MediaService.cycleRepeat()
          }

          IconButton {
            Layout.preferredWidth: root.controlSize
            Layout.preferredHeight: root.controlSize
            winW: root.winW
            winH: root.winH
            icon: "lyrics"
            buttonSize: root.controlSize
            iconSize: root.iconSize
            topLeftRadius: (controlsRow.showShuffle || controlsRow.showRepeat) ? UserInterface.innerRadius : UserInterface.baseRadius
            bottomLeftRadius: (controlsRow.showShuffle || controlsRow.showRepeat) ? UserInterface.innerRadius : UserInterface.baseRadius
            topRightRadius: (MediaService.lyricsOpen && MediaService.lyricsLines.length > 0) ? UserInterface.innerRadius : UserInterface.baseRadius
            bottomRightRadius: (MediaService.lyricsOpen && MediaService.lyricsLines.length > 0) ? UserInterface.innerRadius : UserInterface.baseRadius
            active: MediaService.lyricsOpen
            activeColor: Theme.primary
            activeHoverColor: Qt.lighter(Theme.primary, 1.1)
            activeIconColor: Theme.background
            backgroundColor: Theme.surface
            inactiveHoverColor: Theme.overlay
            interactive: true
            onClicked: MediaService.toggleLyrics()
          }

          IconButton {
            visible: MediaService.lyricsOpen && MediaService.lyricsLines.length > 0
            Layout.preferredWidth: root.controlSize
            Layout.preferredHeight: root.controlSize
            winW: root.winW
            winH: root.winH
            icon: MediaService.lyricsTranslating ? "" : "translate"
            buttonSize: root.controlSize
            iconSize: root.iconSize
            topLeftRadius: UserInterface.innerRadius
            bottomLeftRadius: UserInterface.innerRadius
            topRightRadius: UserInterface.baseRadius
            bottomRightRadius: UserInterface.baseRadius
            active: MediaService.lyricsTranslated
            activeColor: Theme.primary
            activeHoverColor: Qt.lighter(Theme.primary, 1.1)
            activeIconColor: Theme.background
            backgroundColor: Theme.surface
            inactiveHoverColor: Theme.overlay
            interactive: !MediaService.lyricsTranslating
            onClicked: MediaService.toggleLyricsTranslation()

            LoadingIndicator {
              anchors.centerIn: parent
              running: MediaService.lyricsTranslating
              iconSize: root.iconSize
              color: MediaService.lyricsTranslated ? Theme.background : Theme.primary
            }
          }
        }
      }
    }
  }
}
