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

      visible: Config.blurEnabled ? showSlider : (showSlider || osdCard.opacity > 0.01)
      color: "transparent"
      exclusionMode: ExclusionMode.Ignore
      mask: Region {}

      WlrLayershell.layer: WlrLayer.Overlay
      WlrLayershell.namespace: "wisp-osd"
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

      anchors {
        right: true
      }

      margins {
        right: Math.round(osdWindow.inset + osdWindow.sectionSpace)
      }

      implicitWidth: cardWidth
      implicitHeight: cardHeight

      Rectangle {
        id: osdCard
        anchors.fill: parent
        radius: UserInterface.baseRadius
        color: Theme.backdrop
        opacity: Config.blurEnabled ? 1.0 : (osdWindow.showSlider ? 1.0 : 0.0)
        scale: Config.blurEnabled ? 1.0 : (osdWindow.showSlider ? 1.0 : 0.94)

        Behavior on opacity {
          enabled: !Config.blurEnabled
          EffectAnimation {}
        }

        Behavior on scale {
          enabled: !Config.blurEnabled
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

          CapsuleBar {
            Layout.fillHeight: true
            Layout.preferredWidth: osdWindow.trackThickness
            Layout.alignment: Qt.AlignHCenter
            implicitWidth: osdWindow.trackThickness
            orientation: Qt.Vertical
            value: OsdService.value
            gap: osdWindow.gutterSpace
            thickness: osdWindow.trackThickness
            fillColor: OsdService.muted ? Theme.subtle : Theme.primary
            trackColor: Theme.overlayBackdrop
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

      visible: Config.blurEnabled ? showToggle : (showToggle || toggleCard.opacity > 0.01)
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

      margins {
        top: Math.round(toggleOsdWindow.inset + toggleOsdWindow.sectionSpace)
        left: Math.round(toggleOsdWindow.inset + toggleOsdWindow.sectionSpace)
      }

      implicitWidth: toggleSize
      implicitHeight: toggleSize

      Rectangle {
        id: toggleCard
        anchors.fill: parent
        radius: UserInterface.baseRadius
        color: OsdService.muted ? Theme.backdrop : Theme.primaryBackdrop
        opacity: Config.blurEnabled ? 1.0 : (toggleOsdWindow.showToggle ? 1.0 : 0.0)
        scale: Config.blurEnabled ? 1.0 : (toggleOsdWindow.showToggle ? 1.0 : 0.92)

        Behavior on opacity {
          enabled: !Config.blurEnabled
          EffectAnimation {}
        }

        Behavior on scale {
          enabled: !Config.blurEnabled
          SpatialAnimation {}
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
