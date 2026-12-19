import QtQuick
import qs.configs
import qs.services

Item {
  id: root

  property real winW: 0
  property real winH: 0
  property bool available: true
  property bool active: false
  property int revealDelayMs: Math.round(Motion.durationWallpaper * 0.1)
  property int insetMultiplier: 3

  readonly property bool shouldShow: available && Boolean(NiriService.overviewOpen)
  readonly property bool canReveal: shouldShow && root.winW > 0 && root.winH > 0
  readonly property int surfaceInset: Math.round(UserInterface.gutterSize(root.winW, root.winH) * root.insetMultiplier)
  readonly property alias containsMouse: mouseArea.containsMouse
  readonly property alias pressed: mouseArea.pressed
  readonly property alias mouseArea: mouseArea

  default property alias content: contentContainer.data

  signal clicked(var mouse)

  property bool revealed: false

  function syncReveal(): void {
    if (canReveal) {
      revealTimer.interval = Math.max(0, revealDelayMs);
      revealTimer.restart();
    } else {
      revealTimer.stop();
      revealed = false;
    }
  }

  onCanRevealChanged: syncReveal()
  onRevealDelayMsChanged: syncReveal()
  Component.onCompleted: syncReveal()

  Timer {
    id: revealTimer
    interval: Math.max(0, root.revealDelayMs)
    repeat: false
    onTriggered: {
      if (root.canReveal) {
        root.revealed = true;
      }
    }
  }

  visible: shouldShow || opacityAnim.running || scaleAnim.running
  opacity: revealed ? 1.0 : 0.0
  scale: revealed ? (mouseArea.pressed ? 0.94 : (mouseArea.containsMouse ? 1.05 : 1.0)) : 0.85
  transformOrigin: Item.Center

  Behavior on opacity {
    NumberAnimation {
      id: opacityAnim
      duration: Motion.durationMedium
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveEffects
    }
  }

  Behavior on scale {
    NumberAnimation {
      id: scaleAnim
      duration: Motion.durationMedium
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveSpatial
    }
  }

  HoverPlate {
    id: surfaceBg
    surfaceColor: Theme.surface
    inset: root.surfaceInset
    active: root.active
    hovered: mouseArea.containsMouse
    inactiveScale: 0.94
  }

  Item {
    id: contentContainer
    anchors.fill: parent
    scale: mouseArea.pressed ? 0.92 : (mouseArea.containsMouse ? 1.08 : 1.0)
    transformOrigin: Item.Center

    Behavior on scale {
      NumberAnimation {
        duration: Motion.durationMedium
        easing.type: Easing.Bezier
        easing.bezierCurve: Motion.expressiveSpatial
      }
    }
  }

  MouseArea {
    id: mouseArea
    anchors.fill: parent
    enabled: root.shouldShow
    hoverEnabled: true
    cursorShape: root.shouldShow ? Qt.PointingHandCursor : Qt.ArrowCursor
    onClicked: mouse => root.clicked(mouse)
  }
}
