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
  property string idleText: ""
  property string cancelIcon: "close"
  property string confirmIcon: "check"
  property real btnSize: UserInterface.size(winW, winH, "titleMedium")
  property real iconPx: UserInterface.size(winW, winH, "bodySmall")
  property real confirmIconPx: UserInterface.size(winW, winH, "bodySmall")
  property color idleBackgroundColor: Theme.overlayBackdrop
  property color idleHoverColor: Theme.subtleTint
  property color idleIconColor: Theme.text
  property color idleHoverIconColor: Theme.error
  property color idleRippleColor: Theme.primary
  property color confirmColor: Theme.errorBackdrop
  property bool reverseOrder: false
  property real idleTopLeftRadius: UserInterface.baseRadius
  property real idleBottomLeftRadius: UserInterface.baseRadius
  property real idleTopRightRadius: UserInterface.baseRadius
  property real idleBottomRightRadius: UserInterface.baseRadius

  signal confirmed()
  signal cancelled()
  readonly property int gap: Math.max(2, UserInterface.space(winW, winH, "gutter"))
  readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property int labelFontSize: UserInterface.size(winW, winH, "labelMedium")

  layoutDirection: root.reverseOrder ? Qt.RightToLeft : Qt.LeftToRight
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
    iconSize: root.confirmIconPx
    topLeftRadius: root.reverseOrder ? UserInterface.innerRadius : root.idleTopLeftRadius
    bottomLeftRadius: root.reverseOrder ? UserInterface.innerRadius : root.idleBottomLeftRadius
    topRightRadius: root.reverseOrder ? root.idleTopRightRadius : UserInterface.innerRadius
    bottomRightRadius: root.reverseOrder ? root.idleBottomRightRadius : UserInterface.innerRadius
    active: true
    activeColor: root.confirmColor
    activeHoverColor: Qt.lighter(root.confirmColor, 1.12)
    activeIconColor: Theme.background
    onClicked: {
      if (root.confirmTimeoutMs > 0)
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
    id: mainBtn
    readonly property bool showLabel: !root.confirming && root.idleText.length > 0
    Layout.preferredWidth: showLabel ? (idleLabelRow.implicitWidth + root.sectionSpace * 2) : root.btnSize
    Layout.preferredHeight: root.btnSize
    winW: root.winW
    winH: root.winH
    icon: showLabel ? "" : (root.confirming ? root.cancelIcon : root.idleIcon)
    buttonSize: root.btnSize
    iconSize: root.confirming ? root.confirmIconPx : root.iconPx
    topLeftRadius: root.confirming ? (root.reverseOrder ? UserInterface.baseRadius : UserInterface.innerRadius) : root.idleTopLeftRadius
    bottomLeftRadius: root.confirming ? (root.reverseOrder ? UserInterface.baseRadius : UserInterface.innerRadius) : root.idleBottomLeftRadius
    topRightRadius: (root.confirming && root.reverseOrder) ? UserInterface.innerRadius : root.idleTopRightRadius
    bottomRightRadius: (root.confirming && root.reverseOrder) ? UserInterface.innerRadius : root.idleBottomRightRadius
    backgroundColor: root.idleBackgroundColor
    inactiveHoverColor: root.idleHoverColor
    inactiveRippleColor: root.idleRippleColor
    iconColor: root.idleIconColor
    hoverIconColor: root.confirming ? (root.idleIconColor) : root.idleHoverIconColor
    interactive: root.actionEnabled
    onClicked: {
      if (root.confirming) {
        if (root.confirmTimeoutMs > 0)
          root.cancel();
        root.cancelled();
      } else {
        root.confirming = true;
        if (root.confirmTimeoutMs > 0)
          confirmTimer.restart();
      }
    }

    Behavior on Layout.preferredWidth {
      SpatialAnimation {}
    }

    Behavior on topLeftRadius {
      EffectAnimation {}
    }

    Behavior on bottomLeftRadius {
      EffectAnimation {}
    }

    RowLayout {
      id: idleLabelRow
      visible: mainBtn.showLabel
      anchors.centerIn: parent
      spacing: root.gap

      Text {
        visible: root.idleIcon.length > 0
        text: root.idleIcon
        font.family: UserInterface.iconFont
        font.pixelSize: root.iconPx
        color: mainBtn.hovered ? root.idleHoverIconColor : root.idleIconColor
      }

      Text {
        text: root.idleText
        font.family: UserInterface.textFont
        font.pixelSize: root.labelFontSize
        font.weight: Font.DemiBold
        color: mainBtn.hovered ? root.idleHoverIconColor : root.idleIconColor
      }
    }
  }
}
