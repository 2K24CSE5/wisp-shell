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

  readonly property int toggleHeight: UserInterface.controlSize(root.winW, root.winH, "toggle")
  readonly property int maxTextWidth: Math.max(leftMetrics.advanceWidth, rightMetrics.advanceWidth)
  readonly property int toggleWidth: UserInterface.toggleWidth(root.winW, root.winH, root.maxTextWidth)
  readonly property int padding: 3

  implicitWidth: toggleWidth
  implicitHeight: toggleHeight
  scale: clickArea.pressed ? 0.97 : 1.0

  TextMetrics {
    id: leftMetrics
    font.family: UserInterface.textFont
    font.pixelSize: UserInterface.fontSize(root.winW, root.winH, "badge")
    font.weight: Font.DemiBold
    text: root.leftText
  }

  TextMetrics {
    id: rightMetrics
    font.family: UserInterface.textFont
    font.pixelSize: UserInterface.fontSize(root.winW, root.winH, "badge")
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
    color: Color.overlay

    Behavior on color {
      ColorAnimation {
        duration: Motion.durationShort
        easing.type: Easing.Bezier
        easing.bezierCurve: Motion.expressiveEffects
      }
    }

    Behavior on border.color {
      ColorAnimation {
        duration: Motion.durationShort
        easing.type: Easing.Bezier
        easing.bezierCurve: Motion.expressiveEffects
      }
    }

    Rectangle {
      id: thumb
      width: (parent.width / 2) - root.padding
      height: parent.height - (root.padding * 2)
      radius: UserInterface.baseRadius
      anchors.verticalCenter: parent.verticalCenter
      x: root.checked ? (parent.width / 2) : root.padding
      scale: clickArea.pressed ? 0.94 : 1.0

      color: Color.primary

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

      Behavior on color {
        ColorAnimation {
          duration: Motion.durationShort
          easing.type: Easing.Bezier
          easing.bezierCurve: Motion.expressiveEffects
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
          font.pixelSize: UserInterface.fontSize(root.winW, root.winH, "badge")
          font.weight: Font.DemiBold
          color: !root.checked ? Color.background : (clickArea.containsMouse ? Color.text : Color.muted)

          Behavior on color {
            ColorAnimation {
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
          font.pixelSize: UserInterface.fontSize(root.winW, root.winH, "badge")
          font.weight: Font.DemiBold
          color: root.checked ? Color.background : (clickArea.containsMouse ? Color.text : Color.muted)

          Behavior on color {
            ColorAnimation {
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
