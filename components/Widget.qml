import QtQuick
import qs.configs
import qs.services

Item {
  id: root

  property real winW: 0
  property real winH: 0
  property bool available: true
  property bool active: false
  property bool interactive: true
  property bool forceShow: false
  property bool swapHidden: false
  property real barRevealProgress: 1.0
  property color backdropColor: "transparent"
  property int revealDelayMs: Math.round(Motion.durationWallpaper * 0.1)
  property int insetMultiplier: 3

  readonly property bool overviewOpen: Boolean(NiriService.overviewOpen)
  readonly property bool barAnimating: barRevealProgress > 0.01 && barRevealProgress < 0.99
  readonly property bool shouldShow: available && (overviewOpen || root.forceShow || barAnimating)
  readonly property bool hoverScaleEnabled: overviewOpen
  readonly property bool barActiveReveal: !overviewOpen && (root.forceShow || barAnimating)
  readonly property real activeProgress: barActiveReveal ? root.barRevealProgress : 1.0
  readonly property bool canReveal: shouldShow && !root.swapHidden && root.winW > 0 && root.winH > 0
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
    } else if (!barAnimating) {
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

  visible: shouldShow || opacityAnim.running || scaleAnim.running || barAnimating
  opacity: (revealed && !root.swapHidden) ? activeProgress : 0.0
  scale: (revealed && !root.swapHidden) ? ((inputArea.pressed ? 0.94 : (root.hoverScaleEnabled && inputArea.containsMouse ? 1.00 : 1.0)) * (0.92 + 0.08 * activeProgress)) : 0.85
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

  Rectangle {
    id: backdropRect
    readonly property bool showBackdrop: root.backdropColor.a > 0 && root.activeProgress > 0.01
    visible: showBackdrop || backdropOpacityAnim.running
    opacity: showBackdrop ? root.activeProgress : 0.0
    x: -root.surfaceInset
    y: -root.surfaceInset
    width: parent.width + root.surfaceInset * 2
    height: parent.height + root.surfaceInset * 2
    radius: UserInterface.baseRadius
    color: root.backdropColor
    z: -1

    Behavior on opacity {
      NumberAnimation {
        id: backdropOpacityAnim
        duration: Motion.durationShort
        easing.type: Easing.Bezier
        easing.bezierCurve: Motion.expressiveEffects
      }
    }
  }

  HoverPlate {
    id: surfaceBg
    surfaceColor: Theme.surface
    inset: root.surfaceInset
    active: root.active
    hovered: inputArea.containsMouse
    inactiveScale: root.hoverScaleEnabled ? 0.94 : 1.0
  }

  Item {
    id: contentContainer
    anchors.fill: parent
    scale: inputArea.pressed ? 0.92 : (root.hoverScaleEnabled && inputArea.containsMouse ? 1.08 : 1.0)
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
    visible: root.interactive
    enabled: root.interactive && root.shouldShow && !root.swapHidden
    hoverEnabled: root.interactive
    cursorShape: (root.interactive && root.shouldShow && !root.swapHidden) ? Qt.PointingHandCursor : Qt.ArrowCursor
    onClicked: mouse => root.clicked(mouse)
  }
}
