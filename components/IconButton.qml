import QtQuick
import qs.configs
import qs.components

InteractiveSurface {
  id: root

  property real winW: 0
  property real winH: 0

  property string icon: ""
  property real buttonSize: UserInterface.size(winW, winH, "titleMedium")
  property real iconSize: UserInterface.size(winW, winH, "bodyMedium")
  property color backgroundColor: Theme.overlayBackdrop
  property color iconColor: Theme.text
  property color hoverIconColor: root.iconColor

  property bool active: false
  property bool loading: false
  property color activeColor: Theme.primaryBackdrop
  property color activeHoverColor: Qt.lighter(Theme.primary, 1.12)
  property color activeIconColor: Theme.background
  property color activeRippleColor: Theme.background

  property color inactiveHoverColor: Theme.subtleTint
  property color inactiveRippleColor: Theme.primary

  readonly property bool effectiveLoading: root.loading || minSpinTimer.running
  property real loadingProgress: root.effectiveLoading ? 1.0 : 0.0

  onLoadingChanged: {
    if (loading)
      minSpinTimer.restart();
  }

  Behavior on loadingProgress {
    SpatialAnimation {}
  }

  Timer {
    id: minSpinTimer
    interval: 600
    repeat: false
  }

  implicitWidth: root.buttonSize
  implicitHeight: root.buttonSize
  radius: UserInterface.baseRadius
  color: root.active ? root.activeColor : root.backgroundColor
  hoverColor: root.active ? root.activeHoverColor : root.inactiveHoverColor
  rippleColor: root.active ? root.activeRippleColor : root.inactiveRippleColor
  pressedScale: 0.94

  Text {
    anchors.centerIn: parent
    text: root.icon
    font.family: UserInterface.iconFont
    font.pixelSize: root.iconSize
    color: root.active ? root.activeIconColor : (root.hovered ? root.hoverIconColor : root.iconColor)
    opacity: 1.0 - root.loadingProgress
    scale: 1.0 - (0.2 * root.loadingProgress)
    rotation: 45 * root.loadingProgress
  }

  LoadingIndicator {
    anchors.centerIn: parent
    visible: root.loadingProgress > 0.01
    iconSize: Math.round(root.iconSize * 0.85)
    running: root.effectiveLoading
    opacity: root.loadingProgress
    scale: 0.8 + (0.2 * root.loadingProgress)
  }
}
