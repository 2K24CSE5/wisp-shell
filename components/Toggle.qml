import QtQuick
import qs.configs
import qs.components

Item {
  id: root

  property real winW: 0
  property real winH: 0

  property bool checked: false
  property string leftText: "Off"
  property string rightText: "On"

  signal toggled(bool isChecked)

  readonly property int sectionSpace: UserInterface.space(root.winW, root.winH, "section")
  readonly property int gutterSpace: UserInterface.space(root.winW, root.winH, "gutter")

  readonly property int toggleHeight: UserInterface.size(root.winW, root.winH, "titleLarge")
  readonly property int labelFontSize: UserInterface.size(root.winW, root.winH, "labelMedium")
  readonly property int thumbInset: Math.max(2, root.gutterSpace)

  readonly property int maxTextWidth: Math.max(leftMetrics.advanceWidth, rightMetrics.advanceWidth)
  readonly property int slotWidth: root.maxTextWidth + (root.sectionSpace + root.gutterSpace * 3) * 2
  readonly property int toggleWidth: Math.round(root.slotWidth * 2)
  readonly property int outerRadius: UserInterface.baseRadius
  readonly property int thumbRadius: Math.max(UserInterface.innerRadius, root.outerRadius - root.thumbInset)

  implicitWidth: toggleWidth
  implicitHeight: toggleHeight
  scale: clickArea.pressed ? 0.96 : 1.0

  TextMetrics {
    id: leftMetrics
    font.family: UserInterface.textFont
    font.pixelSize: root.labelFontSize
    font.weight: Font.DemiBold
    text: root.leftText
  }

  TextMetrics {
    id: rightMetrics
    font.family: UserInterface.textFont
    font.pixelSize: root.labelFontSize
    font.weight: Font.DemiBold
    text: root.rightText
  }

  Behavior on scale {
    SpatialAnimation {
      duration: Motion.durationMicro
}
  }

  Rectangle {
    id: track
    anchors.fill: parent
    radius: root.outerRadius
    color: Theme.overlayBackdrop
    clip: true

    Surface {
      showResting: false
      radius: track.radius
      surfaceColor: Theme.subtleTint
      hovered: clickArea.containsMouse
      pressed: clickArea.pressed
      pressedScale: 1.0
    }

    Ripple {
      id: toggleRipple
      topLeftRadius: track.radius
      bottomLeftRadius: track.radius
      topRightRadius: track.radius
      bottomRightRadius: track.radius
      rippleColor: Theme.primary
    }

    Rectangle {
      id: thumb
      width: (parent.width / 2) - root.thumbInset
      height: parent.height - (root.thumbInset * 2)
      radius: root.thumbRadius
      anchors.verticalCenter: parent.verticalCenter
      x: root.checked ? (parent.width / 2) : root.thumbInset
      scale: clickArea.pressed ? 0.94 : 1.0

      color: Theme.primaryBackdrop

      Behavior on x {
        SpatialAnimation {}
      }

      Behavior on scale {
        SpatialAnimation {
          duration: Motion.durationMicro
        }
      }
    }

    Row {
      anchors.fill: parent

      Item {
        width: parent.width / 2
        height: parent.height

        Text {
          anchors.centerIn: parent
          text: root.leftText
          font.family: UserInterface.textFont
          font.pixelSize: root.labelFontSize
          font.weight: !root.checked ? Font.Bold : Font.Medium
          color: !root.checked ? Theme.background : Theme.text
          opacity: !root.checked ? 1.0 : (clickArea.containsMouse ? 0.92 : 0.6)

          Behavior on opacity {
            EffectAnimation {}
          }
        }
      }

      Item {
        width: parent.width / 2
        height: parent.height

        Text {
          anchors.centerIn: parent
          text: root.rightText
          font.family: UserInterface.textFont
          font.pixelSize: root.labelFontSize
          font.weight: root.checked ? Font.Bold : Font.Medium
          color: root.checked ? Theme.background : Theme.text
          opacity: root.checked ? 1.0 : (clickArea.containsMouse ? 0.92 : 0.6)

          Behavior on opacity {
            EffectAnimation {}
          }
        }
      }
    }

    MouseArea {
      id: clickArea
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onPressed: mouse => toggleRipple.trigger(mouse.x, mouse.y)
      onClicked: {
        root.toggled(!root.checked);
      }
    }
  }
}
