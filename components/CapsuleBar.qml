import QtQuick
import qs.configs
import qs.components

Item {
  id: root

  property real value: 0.0
  property real gap: 4
  property real thickness: 0
  property int orientation: Qt.Horizontal
  property color fillColor: Theme.primary
  property color trackColor: Theme.overlay
  property bool animate: true
  property int duration: Motion.durationMicro

  readonly property real clampedValue: Math.max(0.0, Math.min(1.0, Number(root.value) || 0.0))
  readonly property bool isHorizontal: root.orientation === Qt.Horizontal
  readonly property real effectiveGap: (root.clampedValue > 0.001 && root.clampedValue < 0.999) ? root.gap : 0

  property real animValue: root.clampedValue
  readonly property real barThickness: root.thickness > 0 ? root.thickness : (root.isHorizontal ? root.height : root.width)
  readonly property real fillSize: (root.isHorizontal ? root.width : root.height) * root.animValue

  Behavior on animValue {
    enabled: root.animate
    SpatialAnimation {
      duration: root.duration
    }
  }

  Rectangle {
    visible: root.isHorizontal && width > 1
    anchors.verticalCenter: parent.verticalCenter
    x: 0
    width: Math.max(0, root.fillSize - (root.effectiveGap * 0.5))
    height: root.barThickness
    radius: height * 0.5
    color: root.fillColor
  }

  Rectangle {
    visible: root.isHorizontal && width > 1
    anchors.verticalCenter: parent.verticalCenter
    x: Math.min(root.width, root.fillSize + (root.effectiveGap * 0.5))
    width: Math.max(0, root.width - x)
    height: root.barThickness
    radius: height * 0.5
    color: root.trackColor
  }

  Rectangle {
    visible: !root.isHorizontal && height > 1
    anchors.horizontalCenter: parent.horizontalCenter
    y: 0
    width: root.barThickness
    height: Math.max(0, root.height - root.fillSize - (root.effectiveGap * 0.5))
    radius: width * 0.5
    color: root.trackColor
  }

  Rectangle {
    visible: !root.isHorizontal && height > 1
    anchors.horizontalCenter: parent.horizontalCenter
    y: root.height - height
    width: root.barThickness
    height: Math.max(0, root.fillSize - (root.effectiveGap * 0.5))
    radius: width * 0.5
    color: root.fillColor
  }
}
