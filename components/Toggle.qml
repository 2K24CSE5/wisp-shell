import QtQuick
import qs.configs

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

  implicitWidth: toggleWidth
  implicitHeight: toggleHeight
  scale: clickArea.pressed ? 0.97 : 1.0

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
    NumberAnimation {
      duration: Motion.durationMicro
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveSpatial
    }
  }

  Rectangle {
    id: track
    anchors.fill: parent
    radius: UserInterface.baseRadius
    color: Theme.overlay

    Rectangle {
      id: thumb
      width: (parent.width / 2) - root.thumbInset
      height: parent.height - (root.thumbInset * 2)
      radius: UserInterface.baseRadius
      anchors.verticalCenter: parent.verticalCenter
      x: root.checked ? (parent.width / 2) : root.thumbInset
      scale: clickArea.pressed ? 0.94 : 1.0

      color: Theme.primary

      Behavior on x {
        NumberAnimation {
          duration: Motion.durationShort
          easing.type: Easing.Bezier
          easing.bezierCurve: Motion.expressiveSpatial
        }
      }

      Behavior on scale {
        NumberAnimation {
          duration: Motion.durationMicro
          easing.type: Easing.Bezier
          easing.bezierCurve: Motion.expressiveSpatial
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
          font.weight: Font.DemiBold
          color: !root.checked ? Theme.background : Theme.text
          opacity: !root.checked ? 1.0 : (clickArea.containsMouse ? 0.95 : 0.65)

          Behavior on opacity {
            NumberAnimation {
              duration: Motion.durationShort
              easing.type: Easing.Bezier
              easing.bezierCurve: Motion.expressiveEffects
            }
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
          font.weight: Font.DemiBold
          color: root.checked ? Theme.background : Theme.text
          opacity: root.checked ? 1.0 : (clickArea.containsMouse ? 0.95 : 0.65)

          Behavior on opacity {
            NumberAnimation {
              duration: Motion.durationShort
              easing.type: Easing.Bezier
              easing.bezierCurve: Motion.expressiveEffects
            }
          }
        }
      }
    }

    MouseArea {
      id: clickArea
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: {
        root.checked = !root.checked;
        root.toggled(root.checked);
      }
    }
  }
}
