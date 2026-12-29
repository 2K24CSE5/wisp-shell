import QtQuick
import qs.configs
import qs.components
import qs.services

Item {
  id: root

  property real winW: 0
  property real winH: 0
  property bool available: true
  property bool active: false
  property bool interactive: true
  property bool swapHidden: false
  property int revealDelayMs: Math.round(Motion.durationWallpaper * 0.1)
  property int insetMultiplier: 3

  readonly property bool overviewOpen: Boolean(NiriService.overviewOpen)
  readonly property bool shouldShow: available && overviewOpen
  readonly property bool canReveal: shouldShow && !swapHidden && winW > 0 && winH > 0
  readonly property int surfaceInset: Math.round(UserInterface.space(winW, winH, "gutter") * insetMultiplier)
  readonly property rect widgetRect: Qt.rect(root.x, root.y, root.width, root.height)
  readonly property alias containsMouse: inputArea.containsMouse
  readonly property alias pressed: inputArea.pressed
  readonly property alias mouseArea: inputArea

  default property alias content: contentContainer.data

  signal clicked(var mouse)

  property bool revealed: false

  function syncReveal() {
    if (canReveal) {
      revealTimer.restart();
    } else {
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

  visible: shouldShow || opacityAnim.running || scaleAnim.running
  opacity: (revealed && !swapHidden) ? 1.0 : 0.0
  scale: (revealed && !swapHidden) ? (inputArea.pressed ? 0.94 : 1.0) : 0.85
  transformOrigin: Item.Center

  Behavior on opacity {
    EffectAnimation {
      id: opacityAnim
      duration: Motion.durationMedium
}
  }

  Behavior on scale {
    SpatialAnimation {
      id: scaleAnim
      duration: Motion.durationMedium
}
  }

  Rectangle {
    anchors {
      fill: parent
      margins: -root.surfaceInset
    }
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
      SpatialAnimation {
        duration: Motion.durationMedium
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
