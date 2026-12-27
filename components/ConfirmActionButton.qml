import QtQuick
import QtQuick.Layouts
import qs.configs
import qs.components

RowLayout {
  id: root

  property real winW: 0
  property real winH: 0
  property bool actionEnabled: true
  property bool confirming: false
  property int confirmTimeoutMs: 4000
  property string idleIcon: "delete"
  property string cancelIcon: "close"
  property string confirmIcon: "check"
  property real btnSize: UserInterface.size(winW, winH, "titleMedium")
  property color idleBackgroundColor: Theme.overlay
  property color idleHoverColor: Theme.subtle
  property color idleIconColor: Theme.text
  property color idleHoverIconColor: Theme.error
  property color idleRippleColor: Theme.primary

  signal confirmed()

  readonly property int iconPx: UserInterface.size(winW, winH, "bodySmall")
  readonly property int gap: Math.max(2, UserInterface.space(winW, winH, "gutter"))

  spacing: confirming ? gap : 0

  onActionEnabledChanged: {
    if (!actionEnabled && confirming)
      cancel();
  }

  function cancel(): void {
    confirmTimer.stop();
    root.confirming = false;
  }

  Timer {
    id: confirmTimer
    interval: root.confirmTimeoutMs
    onTriggered: root.confirming = false
  }

  Behavior on spacing {
    SpatialAnimation {}
  }

  IconButton {
    Layout.preferredWidth: root.confirming ? root.btnSize : 0
    Layout.preferredHeight: root.btnSize
    opacity: root.confirming ? 1.0 : 0.0
    interactive: root.confirming
    winW: root.winW
    winH: root.winH
    icon: root.confirmIcon
    buttonSize: root.btnSize
    iconSize: root.iconPx
    topLeftRadius: UserInterface.baseRadius
    bottomLeftRadius: UserInterface.baseRadius
    topRightRadius: UserInterface.innerRadius
    bottomRightRadius: UserInterface.innerRadius
    active: true
    activeColor: Theme.error
    activeHoverColor: Qt.lighter(Theme.error, 1.12)
    activeIconColor: Theme.background
    onClicked: {
      root.cancel();
      root.confirmed();
    }

    Behavior on Layout.preferredWidth {
      SpatialAnimation {}
    }

    Behavior on opacity {
      EffectAnimation {}
    }
  }

  IconButton {
    Layout.preferredWidth: root.btnSize
    Layout.preferredHeight: root.btnSize
    winW: root.winW
    winH: root.winH
    icon: root.confirming ? root.cancelIcon : root.idleIcon
    buttonSize: root.btnSize
    iconSize: root.iconPx
    topLeftRadius: root.confirming ? UserInterface.innerRadius : UserInterface.baseRadius
    bottomLeftRadius: root.confirming ? UserInterface.innerRadius : UserInterface.baseRadius
    topRightRadius: UserInterface.baseRadius
    bottomRightRadius: UserInterface.baseRadius
    backgroundColor: root.idleBackgroundColor
    inactiveHoverColor: root.idleHoverColor
    inactiveRippleColor: root.idleRippleColor
    iconColor: root.idleIconColor
    hoverIconColor: root.confirming ? (root.idleIconColor) : root.idleHoverIconColor
    interactive: root.actionEnabled
    onClicked: {
      if (root.confirming) {
        root.cancel();
      } else {
        root.confirming = true;
        confirmTimer.restart();
      }
    }

    Behavior on topLeftRadius {
      EffectAnimation {}
    }

    Behavior on bottomLeftRadius {
      EffectAnimation {}
    }
  }
}
