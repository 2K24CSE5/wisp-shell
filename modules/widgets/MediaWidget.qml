pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.configs
import qs.services
import qs.components

Widget {
  id: root

  readonly property int sectionSpace: UserInterface.space(root.winW, root.winH, "section")
  readonly property int gutterSpace: UserInterface.space(root.winW, root.winH, "gutter")
  readonly property int iconSize: UserInterface.size(root.winW, root.winH, "bodyMedium")
  readonly property int btnSize: Math.round((UserInterface.size(root.winW, root.winH, "titleSmall") + UserInterface.size(root.winW, root.winH, "titleMedium")) * 0.5)
  readonly property int artSize: UserInterface.size(root.winW, root.winH, "titleMedium")
  readonly property int titleFontSize: UserInterface.size(root.winW, root.winH, "labelMedium")
  readonly property int subFontSize: UserInterface.size(root.winW, root.winH, "labelSmall")

  readonly property int widgetWidth: UserInterface.size(root.winW, root.winH, "mediaWidgetWidth")
  readonly property int widgetHeight: artSize + sectionSpace

  width: widgetWidth
  height: widgetHeight
  implicitWidth: widgetWidth
  implicitHeight: widgetHeight
  interactive: false
  insetMultiplier: 0

  property string lastPlayerKey: ""

  Component.onCompleted: {
    lastPlayerKey = MediaService.activePlayerKey;
  }

  Connections {
    target: MediaService
    function onActivePlayerKeyChanged() {
      if (MediaService.activePlayerKey === root.lastPlayerKey)
        return;
      root.lastPlayerKey = MediaService.activePlayerKey;
      widgetSwapAnim.restart();
    }
  }

  NumberAnimation {
    id: widgetSwapAnim
    target: infoRow
    property: "opacity"
    from: 0.0
    to: 1.0
    duration: Motion.durationShort
    easing.type: Easing.OutCubic
  }

  Rectangle {
    id: pill
    anchors.fill: parent
    radius: UserInterface.baseRadius
    color: "transparent"
    scale: pillMouse.pressed ? 0.96 : (root.overviewOpen && pillHover.hovered ? 1.02 : 1.0)
    transformOrigin: Item.Center

    Behavior on scale {
      SpatialAnimation {
        duration: Motion.durationMedium
      }
    }

    Rectangle {
      anchors.fill: parent
      radius: UserInterface.baseRadius
      color: Theme.background
      opacity: WidgetsService.overviewSettled ? 1.0 : 0.0

      Behavior on opacity {
        EffectAnimation {
          duration: Motion.durationShort
        }
      }
    }

    HoverPlate {
      surfaceColor: Theme.surface
      inset: 0
      active: MediaService.isOpen
      hovered: pillHover.hovered
      inactiveScale: root.overviewOpen ? 0.96 : 1.0
    }

    HoverHandler {
      id: pillHover
      onHoveredChanged: WidgetsService.setPointerOverWidget(hovered)
    }

    RowLayout {
      anchors {
        fill: parent
        leftMargin: root.sectionSpace
        rightMargin: root.sectionSpace
      }
      spacing: root.sectionSpace

      Item {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.alignment: Qt.AlignVCenter

        MouseArea {
          id: pillMouse
          anchors {
            fill: parent
            leftMargin: -root.sectionSpace
            topMargin: -Math.round(root.sectionSpace * 0.5)
            bottomMargin: -Math.round(root.sectionSpace * 0.5)
          }
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onClicked: MediaService.toggleFromWidget(root.widgetRect)
        }

        RowLayout {
          id: infoRow
          anchors.fill: parent
          spacing: root.sectionSpace

          ClippingRectangle {
            Layout.preferredWidth: root.artSize
            Layout.preferredHeight: root.artSize
            Layout.alignment: Qt.AlignVCenter
            radius: UserInterface.baseRadius
            color: artThumb.visible ? Theme.surface : "transparent"

            Image {
              id: artThumb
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
              width: parent.width
              height: parent.height
              horizontalAlignment: Text.AlignHCenter
              verticalAlignment: Text.AlignVCenter
              visible: !artThumb.visible
              text: "music_note"
              font.family: UserInterface.iconFont
              font.pixelSize: root.iconSize
              color: Theme.text
            }
          }

          ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 0

            Text {
              Layout.fillWidth: true
              verticalAlignment: Text.AlignVCenter
              text: MediaService.title
              font.family: UserInterface.textFont
              font.pixelSize: root.titleFontSize
              font.weight: Font.DemiBold
              color: Theme.text
              maximumLineCount: 1
              elide: Text.ElideRight
            }

            Text {
              Layout.fillWidth: true
              verticalAlignment: Text.AlignVCenter
              text: MediaService.artist
              font.family: UserInterface.textFont
              font.pixelSize: root.subFontSize
              color: Theme.muted
              maximumLineCount: 1
              elide: Text.ElideRight
            }
          }
        }
      }

      MediaControls {
        Layout.alignment: Qt.AlignVCenter
        Layout.preferredHeight: root.btnSize
        winW: root.winW
        winH: root.winH
        buttonSize: root.btnSize
        iconSize: root.iconSize
        showExtraControls: false
      }
    }
  }
}
