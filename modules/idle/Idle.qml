pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.configs
import qs.services

Variants {
  model: Quickshell.screens

  // qmllint disable uncreatable-type
  PanelWindow {
    id: dimWindow
    required property var modelData
    screen: modelData
    color: "transparent"
    visible: IdleService.dimming || IdleService.screenBlanked || dimCurtain.opacity > 0.01
    exclusionMode: ExclusionMode.Ignore
    mask: IdleService.screenBlanked ? null : emptyMask

    Region {
      id: emptyMask
    }

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "wisp-idle-dim"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    anchors {
      top: true
      bottom: true
      left: true
      right: true
    }

    Rectangle {
      id: dimCurtain
      anchors.fill: parent
      color: "#000000"
      opacity: 0.0

      NumberAnimation {
        id: fadeInAnim
        target: dimCurtain
        property: "opacity"
        from: 0.0
        to: 1.0
        duration: IdleService.fadeDurationMs
        easing.type: Easing.InOutCubic
      }

      NumberAnimation {
        id: fadeOutAnim
        target: dimCurtain
        property: "opacity"
        to: 0.0
        duration: Motion.durationMicro
        easing.type: Easing.OutCubic
      }

      Connections {
        target: IdleService
        function onDimmingChanged() {
          if (IdleService.dimming) {
            fadeOutAnim.stop();
            fadeInAnim.restart();
          } else {
            fadeInAnim.stop();
            if (!IdleService.screenBlanked && dimCurtain.opacity > 0.0)
              fadeOutAnim.restart();
          }
        }
        function onScreenBlankedChanged() {
          if (IdleService.screenBlanked) {
            fadeInAnim.stop();
            fadeOutAnim.stop();
            dimCurtain.opacity = 1.0;
          } else if (!IdleService.dimming) {
            fadeInAnim.stop();
            fadeOutAnim.stop();
            dimCurtain.opacity = 0.0;
          }
        }
      }

      MouseArea {
        anchors.fill: parent
        enabled: IdleService.screenBlanked
        cursorShape: Qt.BlankCursor
        onPressed: IdleService.wake()
      }
    }
  }
}
