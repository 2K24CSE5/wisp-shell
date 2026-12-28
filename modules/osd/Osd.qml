pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.configs
import qs.services
import qs.components

Scope {
  Variants {
    model: Quickshell.screens

    // qmllint disable uncreatable-type
    PanelWindow {
      id: osdWindow
      required property var modelData
      screen: modelData

      readonly property real screenW: (screen && screen.width > 0) ? screen.width : 1440
      readonly property real screenH: (screen && screen.height > 0) ? screen.height : 900
      readonly property int layoutSpace: UserInterface.space(screenW, screenH, "layout")
      readonly property int sectionSpace: UserInterface.space(screenW, screenH, "section")
      readonly property int gutterSpace: UserInterface.space(screenW, screenH, "gutter")
      readonly property int iconSize: UserInterface.size(screenW, screenH, "bodyLarge")
      readonly property int labelFontSize: UserInterface.size(screenW, screenH, "bodyCompact")
      readonly property int trackThickness: UserInterface.size(screenW, screenH, "bodyMedium")
      readonly property int cardWidth: UserInterface.size(screenW, screenH, "osdWidth")
      readonly property int cardHeight: Math.min(screenH - layoutSpace * 4, UserInterface.size(screenW, screenH, "osdHeight"))
      readonly property real maxInset: UserInterface.overviewInset(screenW, screenH, "target")
      property real inset: UserInterface.overviewInset(screenW, screenH, "inset")
      readonly property bool isFocusedScreen: NiriService.isFocusedScreen(screen)
      readonly property bool showSlider: isFocusedScreen && OsdService.visible && OsdService.kind !== "toggle"

      Behavior on inset {
        EffectAnimation {
          duration: Motion.durationWallpaper
        }
      }

      visible: showSlider || osdCard.opacity > 0.01
      color: "transparent"
      exclusionMode: ExclusionMode.Ignore
      mask: Region {}

      WlrLayershell.layer: WlrLayer.Overlay
      WlrLayershell.namespace: "wisp-osd"
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

      anchors {
        top: true
        bottom: true
        right: true
      }

      implicitWidth: cardWidth + maxInset + sectionSpace * 2

      Rectangle {
        id: osdCard
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
        anchors.rightMargin: osdWindow.inset + osdWindow.sectionSpace
        width: osdWindow.cardWidth
        height: osdWindow.cardHeight
        radius: UserInterface.baseRadius
        color: Theme.background
        opacity: osdWindow.showSlider ? 1.0 : 0.0
        scale: osdWindow.showSlider ? 1.0 : 0.94

        Behavior on opacity {
          EffectAnimation {}
        }

        Behavior on scale {
          SpatialAnimation {}
        }

        ColumnLayout {
          anchors {
            fill: parent
            topMargin: osdWindow.sectionSpace
            bottomMargin: osdWindow.sectionSpace
            leftMargin: osdWindow.gutterSpace
            rightMargin: osdWindow.gutterSpace
          }
          spacing: osdWindow.sectionSpace

          Text {
            Layout.alignment: Qt.AlignHCenter
            horizontalAlignment: Text.AlignHCenter
            text: OsdService.valueText
            font.family: UserInterface.textFont
            font.pixelSize: osdWindow.labelFontSize
            font.weight: Font.DemiBold
            color: OsdService.muted ? Theme.muted : Theme.text
          }

          Item {
            id: osdTrack
            Layout.fillHeight: true
            Layout.preferredWidth: osdWindow.trackThickness
            Layout.alignment: Qt.AlignHCenter
            implicitWidth: osdWindow.trackThickness
            width: osdWindow.trackThickness

            property real animValue: OsdService.value
            readonly property real effectiveGap: (animValue > 0.001 && animValue < 0.999) ? osdWindow.gutterSpace : 0
            readonly property real fillHeight: height * animValue

            Behavior on animValue {
              NumberAnimation {
                duration: Motion.durationMicro
                easing.type: Easing.OutCubic
              }
            }

            Rectangle {
              anchors.horizontalCenter: parent.horizontalCenter
              width: osdWindow.trackThickness
              height: Math.max(0, osdTrack.height - osdTrack.fillHeight - (osdTrack.effectiveGap * 0.5))
              y: 0
              radius: width * 0.5
              visible: height > 1
              color: Theme.overlay
            }

            Rectangle {
              anchors.horizontalCenter: parent.horizontalCenter
              width: osdWindow.trackThickness
              height: Math.max(0, osdTrack.fillHeight - (osdTrack.effectiveGap * 0.5))
              y: osdTrack.height - height
              radius: width * 0.5
              visible: height > 1
              color: OsdService.muted ? Theme.subtle : Theme.primary
            }
          }

          Text {
            Layout.alignment: Qt.AlignHCenter
            text: OsdService.icon
            font.family: UserInterface.iconFont
            font.pixelSize: osdWindow.iconSize
            color: OsdService.muted ? Theme.muted : Theme.text
          }
        }
      }
    }
  }

  Variants {
    model: Quickshell.screens

    // qmllint disable uncreatable-type
    PanelWindow {
      id: toggleOsdWindow
      required property var modelData
      screen: modelData

      readonly property real screenW: (screen && screen.width > 0) ? screen.width : 1440
      readonly property real screenH: (screen && screen.height > 0) ? screen.height : 900
      readonly property int sectionSpace: UserInterface.space(screenW, screenH, "section")
      readonly property int iconSize: UserInterface.size(screenW, screenH, "bodyLarge")
      readonly property int toggleSize: UserInterface.size(screenW, screenH, "titleLarge")
      readonly property real maxInset: UserInterface.overviewInset(screenW, screenH, "target")
      property real inset: UserInterface.overviewInset(screenW, screenH, "inset")
      readonly property bool isFocusedScreen: NiriService.isFocusedScreen(screen)
      readonly property bool showToggle: isFocusedScreen && OsdService.visible && OsdService.kind === "toggle"

      Behavior on inset {
        EffectAnimation {
          duration: Motion.durationWallpaper
        }
      }

      visible: showToggle || toggleCard.opacity > 0.01
      color: "transparent"
      exclusionMode: ExclusionMode.Ignore
      mask: Region {}

      WlrLayershell.layer: WlrLayer.Overlay
      WlrLayershell.namespace: "wisp-osd-toggle"
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

      anchors {
        top: true
        left: true
      }

      implicitWidth: toggleSize + maxInset + sectionSpace
      implicitHeight: toggleSize + maxInset + sectionSpace

      Rectangle {
        id: toggleCard
        anchors.top: parent.top
        anchors.topMargin: Math.round(toggleOsdWindow.inset + toggleOsdWindow.sectionSpace)
        anchors.left: parent.left
        anchors.leftMargin: Math.round(toggleOsdWindow.inset + toggleOsdWindow.sectionSpace)
        width: toggleOsdWindow.toggleSize
        height: toggleOsdWindow.toggleSize
        radius: UserInterface.baseRadius
        color: OsdService.muted ? Theme.background : Theme.primary
        opacity: toggleOsdWindow.showToggle ? 1.0 : 0.0
        scale: toggleOsdWindow.showToggle ? 1.0 : 0.92

        Behavior on opacity {
          EffectAnimation {}
        }

        Behavior on scale {
          SpatialAnimation {}
        }

        Behavior on color {
          ColorAnimation {
            duration: Motion.durationShort
          }
        }

        Text {
          anchors.centerIn: parent
          anchors.verticalCenterOffset: Math.round(toggleOsdWindow.iconSize * 0.06)
          width: parent.width
          height: parent.height
          horizontalAlignment: Text.AlignHCenter
          verticalAlignment: Text.AlignVCenter
          text: OsdService.icon
          font.family: UserInterface.iconFont
          font.pixelSize: toggleOsdWindow.iconSize
          color: OsdService.muted ? Theme.muted : Theme.background
        }
      }
    }
  }
}
