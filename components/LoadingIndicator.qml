import QtQuick
import QtQuick.Shapes
import qs.configs
import qs.components

Item {
  id: root

  property bool running: true
  property real iconSize: 18
  property color color: Theme.primary

  width: iconSize
  height: iconSize
  opacity: running ? 1.0 : 0.0
  visible: opacity > 0.01

  Behavior on opacity {
    EffectAnimation {}
  }

  Item {
    anchors.fill: parent
    transformOrigin: Item.Center

    RotationAnimation on rotation {
      from: 0
      to: 360
      duration: 900
      loops: Animation.Infinite
      running: root.running && root.visible
    }

    Shape {
      anchors.fill: parent
      preferredRendererType: Shape.CurveRenderer

      ShapePath {
        fillColor: "transparent"
        strokeColor: root.color
        strokeWidth: 2
        capStyle: ShapePath.RoundCap

        PathAngleArc {
          centerX: root.width / 2
          centerY: root.height / 2
          radiusX: Math.max(1, (Math.min(root.width, root.height) - 4) / 2)
          radiusY: Math.max(1, (Math.min(root.width, root.height) - 4) / 2)
          startAngle: 0
          sweepAngle: 240
        }
      }
    }
  }
}
