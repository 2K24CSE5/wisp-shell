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
  readonly property bool shouldShow: available && (overviewOpen || forceShow || barAnimating)
  readonly property real activeProgress: (!overviewOpen && (forceShow || barAnimating)) ? barRevealProgress : 1.0
  readonly property bool canReveal: shouldShow && !swapHidden && winW > 0 && winH > 0
  readonly property int surfaceInset: Math.round(UserInterface.space(winW, winH, "gutter") * insetMultiplier)
  readonly property alias containsMouse: inputArea.containsMouse
  readonly property alias pressed: inputArea.pressed
  readonly property alias mouseArea: inputArea

  default property alias content: contentContainer.data

  signal clicked(var mouse)

  property bool revealed: false

  function syncReveal() {
    if (canReveal) {
      revealTimer.restart();
    } else if (!barAnimating) {
      revealTimer.stop();
      revealed = false;
    }
  }

  onCanRevealChanged: syncReveal()
  Component.onCompleted: syncReveal()
  Component.onDestruction: {
    if (inputArea.containsMouse)
      WidgetsService.setPointerOverWidget(false);
  }

  Timer {
    id: revealTimer
    interval: Math.max(0, root.revealDelayMs)
    onTriggered: {
      if (root.canReveal)
        root.revealed = true;
    }
  }

  visible: shouldShow || opacityAnim.running || scaleAnim.running || barAnimating
  opacity: (revealed && !swapHidden) ? activeProgress : 0.0
  scale: (revealed && !swapHidden) ? (inputArea.pressed ? 0.94 : 1.0) * (0.92 + 0.08 * activeProgress) : 0.85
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
    surfaceColor: Theme.surface
    inset: root.surfaceInset
    active: root.active
    hovered: inputArea.containsMouse
    inactiveScale: root.overviewOpen ? 0.94 : 1.0
  }

  Item {
    id: contentContainer
    anchors.fill: parent
    scale: inputArea.pressed ? 0.92 : (root.overviewOpen && inputArea.containsMouse ? 1.08 : 1.0)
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
    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
    onEntered: WidgetsService.setPointerOverWidget(true)
    onExited: WidgetsService.setPointerOverWidget(false)
    onEnabledChanged: {
      if (!enabled && containsMouse)
        WidgetsService.setPointerOverWidget(false);
    }
    onClicked: mouse => root.clicked(mouse)
  }
}
