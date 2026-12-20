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
  readonly property int widgetGutterSpace: UserInterface.space(root.winW, root.winH, "gutter")
  readonly property int surfaceInset: Math.round(root.widgetGutterSpace * root.insetMultiplier)
  readonly property alias containsMouse: inputArea.containsMouse
  readonly property alias pressed: inputArea.pressed
  readonly property alias mouseArea: inputArea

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
  scale: revealed ? (inputArea.pressed ? 0.94 : (inputArea.containsMouse ? 1.05 : 1.0)) : 0.85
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
    hovered: inputArea.containsMouse
    inactiveScale: 0.94
  }

  Item {
    id: contentContainer
    anchors.fill: parent
    scale: inputArea.pressed ? 0.92 : (inputArea.containsMouse ? 1.08 : 1.0)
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
    id: inputArea
    anchors.fill: parent
    enabled: root.shouldShow
    hoverEnabled: true
    cursorShape: root.shouldShow ? Qt.PointingHandCursor : Qt.ArrowCursor
    onClicked: mouse => root.clicked(mouse)
  }
}
