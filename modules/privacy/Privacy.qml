pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.services
import qs.configs

Scope {
  Variants {
    model: Quickshell.screens

    // qmllint disable uncreatable-type
    PanelWindow {
      id: indicatorWindow
      required property var modelData
      screen: modelData

      readonly property real screenW: (screen && screen.width > 0) ? screen.width : 1440
      readonly property real screenH: (screen && screen.height > 0) ? screen.height : 900
      readonly property int sectionSpace: UserInterface.space(screenW, screenH, "section")
      readonly property int gutterSpace: UserInterface.space(screenW, screenH, "gutter")
      readonly property int dotSize: UserInterface.size(screenW, screenH, "nano")
      readonly property int edgeSpace: gutterSpace * 2
      readonly property bool isFocusedScreen: NiriService.isFocusedScreen(screen)
      readonly property bool showIndicator: isFocusedScreen && PrivacyService.anyActive && !NiriService.overviewOpen

      visible: showIndicator || indicatorDots.opacity > 0.01
      color: "transparent"
      exclusionMode: ExclusionMode.Ignore
      mask: Region {}

      WlrLayershell.layer: WlrLayer.Overlay
      WlrLayershell.namespace: "wisp-privacy-indicator"
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

      anchors {
        bottom: true
        right: true
      }

      implicitWidth: indicatorDots.implicitWidth + edgeSpace * 2
      implicitHeight: indicatorDots.implicitHeight + edgeSpace * 2

      RowLayout {
        id: indicatorDots
        anchors {
          right: parent.right
          bottom: parent.bottom
          rightMargin: indicatorWindow.edgeSpace
          bottomMargin: indicatorWindow.edgeSpace
        }
        spacing: indicatorWindow.gutterSpace * 2
        opacity: indicatorWindow.showIndicator ? 1.0 : 0.0
        scale: indicatorWindow.showIndicator ? 1.0 : 0.5

        Behavior on opacity {
          EffectAnimation {}
        }

        Behavior on scale {
          SpatialAnimation {}
        }

        Repeater {
          model: PrivacyService.activeEntries

          delegate: Rectangle {
            required property var modelData
            Layout.preferredWidth: indicatorWindow.dotSize
            Layout.preferredHeight: indicatorWindow.dotSize
            radius: indicatorWindow.dotSize * 0.5
            color: modelData.key === "screen" ? Theme.error : Theme.primary
          }
        }
      }
    }
  }

  Modal {
    id: privacyModal
    namespace: "wisp-privacy"
    open: PrivacyService.isOpen
    needsKeyboard: true
    anchoredToRect: PrivacyService.anchorRect.width > 0
    anchorRect: PrivacyService.anchorRect
    anchorAbove: !WidgetsService.widgetsAtTop
    cardWidthFor: (w, h) => UserInterface.size(w, h, "privacyWidth")
    cardHeightFor: (w, h) => 0
    onDismissed: PrivacyService.close()

    Item {
      id: root

      property real winW: 0
      property real winH: 0

      readonly property int layoutSpace: UserInterface.space(winW, winH, "layout")
      readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
      readonly property int gutterSpace: UserInterface.space(winW, winH, "gutter")

      readonly property int headerFontSize: UserInterface.size(winW, winH, "bodyLarge")
      readonly property int titleFontSize: UserInterface.size(winW, winH, "bodySmall")
      readonly property int subFontSize: UserInterface.size(winW, winH, "labelMedium")
      readonly property int iconSize: UserInterface.size(winW, winH, "titleSmall")

      implicitHeight: bodyLayout.implicitHeight + (layoutSpace * 2)

      ColumnLayout {
        id: bodyLayout
        anchors {
          left: parent.left
          right: parent.right
          top: parent.top
          margins: root.layoutSpace
        }
        spacing: root.sectionSpace

        Text {
          Layout.fillWidth: true
          text: "Privacy"
          font.family: UserInterface.textFont
          font.pixelSize: root.headerFontSize
          font.weight: Font.Bold
          color: Theme.text
          verticalAlignment: Text.AlignVCenter
        }

        EmptyState {
          visible: !PrivacyService.anyActive
          Layout.fillWidth: true
          Layout.alignment: Qt.AlignHCenter
          Layout.topMargin: root.sectionSpace
          Layout.bottomMargin: root.sectionSpace
          winW: root.winW
          winH: root.winH
          icon: "shield"
          title: "No Active Devices"
          subtitle: "Microphone, camera, and screen are idle"
        }

        ColumnLayout {
          visible: PrivacyService.anyActive
          Layout.fillWidth: true
          spacing: root.sectionSpace

          Repeater {
            model: PrivacyService.activeEntries

            delegate: Rectangle {
              id: entryCard
              required property var modelData
              Layout.fillWidth: true
              radius: UserInterface.baseRadius
              color: Theme.surface
              implicitHeight: entryRow.implicitHeight + (root.sectionSpace * 2)

              RowLayout {
                id: entryRow
                anchors {
                  left: parent.left
                  right: parent.right
                  verticalCenter: parent.verticalCenter
                  leftMargin: root.layoutSpace
                  rightMargin: root.layoutSpace
                }
                spacing: root.sectionSpace

                Text {
                  text: entryCard.modelData.icon
                  font.family: UserInterface.iconFont
                  font.pixelSize: root.iconSize
                  color: entryCard.modelData.key === "screen" ? Theme.error : Theme.primary
                  Layout.alignment: Qt.AlignVCenter
                }

                ColumnLayout {
                  Layout.fillWidth: true
                  Layout.alignment: Qt.AlignVCenter
                  spacing: root.gutterSpace

                  Text {
                    Layout.fillWidth: true
                    text: entryCard.modelData.label
                    font.family: UserInterface.textFont
                    font.pixelSize: root.titleFontSize
                    font.weight: Font.DemiBold
                    color: Theme.text
                    elide: Text.ElideRight
                  }

                  Text {
                    Layout.fillWidth: true
                    text: entryCard.modelData.apps.join(", ")
                    font.family: UserInterface.textFont
                    font.pixelSize: root.subFontSize
                    color: Theme.muted
                    elide: Text.ElideRight
                    maximumLineCount: 2
                    wrapMode: Text.WordWrap
                  }
                }
              }
            }
          }
        }
      }
    }
  }
}
