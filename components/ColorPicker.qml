pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.configs

ColumnLayout {
  id: root

  property real winW: 0
  property real winH: 0
  property color value: "#84d6c2"

  signal colorPicked(string hexColor)

  readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property int gutterSpace: UserInterface.space(winW, winH, "gutter")
  readonly property int padHeight: UserInterface.size(winW, winH, "displayLarge")
  readonly property int hueHeight: UserInterface.size(winW, winH, "bodySmall")
  readonly property int knobSize: UserInterface.size(winW, winH, "bodySmall")

  property real hue: 0.5
  property real sat: 0.5
  property real val: 0.5

  spacing: root.sectionSpace

  Component.onCompleted: syncFromColor(value)

  function syncFromColor(col) {
    if (!col)
      return;
    const h = col.hsvHue;
    hue = h >= 0 ? h : hue;
    sat = Math.max(0, Math.min(1, col.hsvSaturation));
    val = Math.max(0, Math.min(1, col.hsvValue));
  }

  function toHex(col) {
    const r = Math.round(col.r * 255).toString(16).padStart(2, "0");
    const g = Math.round(col.g * 255).toString(16).padStart(2, "0");
    const b = Math.round(col.b * 255).toString(16).padStart(2, "0");
    return "#" + r + g + b;
  }

  function emitCurrent() {
    root.colorPicked(toHex(Qt.hsva(hue, sat, val, 1.0)));
  }

  onValueChanged: {
    if (!svMouse.pressed && !hueMouse.pressed)
      syncFromColor(value);
  }

  Item {
    id: svPad
    Layout.fillWidth: true
    Layout.preferredHeight: root.padHeight

    Rectangle {
      anchors.fill: parent
      radius: UserInterface.innerRadius
      color: Qt.hsva(root.hue, 1.0, 1.0, 1.0)
      clip: true

      Rectangle {
        anchors.fill: parent
        radius: parent.radius
        gradient: Gradient {
          orientation: Gradient.Horizontal
          GradientStop {
            position: 0.0
            color: "#ffffff"
          }
          GradientStop {
            position: 1.0
            color: "transparent"
          }
        }
      }

      Rectangle {
        anchors.fill: parent
        radius: parent.radius
        gradient: Gradient {
          orientation: Gradient.Vertical
          GradientStop {
            position: 0.0
            color: "transparent"
          }
          GradientStop {
            position: 1.0
            color: "#000000"
          }
        }
      }

      Rectangle {
        x: Math.round(root.sat * parent.width - width / 2)
        y: Math.round((1.0 - root.val) * parent.height - height / 2)
        width: root.knobSize
        height: root.knobSize
        radius: width / 2
        color: Qt.hsva(root.hue, root.sat, root.val, 1.0)
        border.width: 2
        border.color: "#ffffff"
      }

      MouseArea {
        id: svMouse
        anchors.fill: parent
        cursorShape: Qt.CrossCursor

        function updateFromMouse(mx, my) {
          root.sat = Math.max(0.0, Math.min(1.0, mx / Math.max(1, width)));
          root.val = Math.max(0.0, Math.min(1.0, 1.0 - my / Math.max(1, height)));
          root.emitCurrent();
        }

        onPressed: mouse => updateFromMouse(mouse.x, mouse.y)
        onPositionChanged: mouse => {
          if (pressed)
            updateFromMouse(mouse.x, mouse.y);
        }
      }
    }
  }

  Item {
    id: hueBar
    Layout.fillWidth: true
    Layout.preferredHeight: root.hueHeight

    Rectangle {
      anchors.fill: parent
      radius: height / 2
      gradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop {
          position: 0.0
          color: "#ff0000"
        }
        GradientStop {
          position: 0.17
          color: "#ffff00"
        }
        GradientStop {
          position: 0.33
          color: "#00ff00"
        }
        GradientStop {
          position: 0.5
          color: "#00ffff"
        }
        GradientStop {
          position: 0.67
          color: "#0000ff"
        }
        GradientStop {
          position: 0.83
          color: "#ff00ff"
        }
        GradientStop {
          position: 1.0
          color: "#ff0000"
        }
      }

      Rectangle {
        x: Math.round(root.hue * (parent.width - width))
        anchors.verticalCenter: parent.verticalCenter
        width: root.knobSize
        height: root.knobSize
        radius: width / 2
        color: Qt.hsva(root.hue, 1.0, 1.0, 1.0)
        border.width: 2
        border.color: "#ffffff"
      }

      MouseArea {
        id: hueMouse
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor

        function updateFromMouse(mx) {
          root.hue = Math.max(0.0, Math.min(1.0, mx / Math.max(1, width)));
          root.emitCurrent();
        }

        onPressed: mouse => updateFromMouse(mouse.x)
        onPositionChanged: mouse => {
          if (pressed)
            updateFromMouse(mouse.x);
        }
      }
    }
  }
}
