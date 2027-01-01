import QtQuick
import qs.configs
import qs.components

Item {
  id: root

  property real value: 0.0
  property real gap: 4
  property real thickness: 0
  property int orientation: Qt.Horizontal
  property color fillColor: Theme.primaryBackdrop
  property color trackColor: Theme.overlayBackdrop
  property bool animate: true
  property int duration: Motion.durationMicro
  property bool interactive: false
  property real maxValue: 1.0
  property real wheelStep: 0.05
  property real hitPadding: 0

  signal moved(real newValue)

  readonly property real clampedValue: Math.max(0.0, Math.min(1.0, Number(root.value) || 0.0))
  readonly property bool isHorizontal: root.orientation === Qt.Horizontal
  readonly property real effectiveGap: (root.clampedValue > 0.001 && root.clampedValue < 0.999) ? root.gap : 0

  property real animValue: root.clampedValue
  readonly property real barThickness: root.thickness > 0 ? root.thickness : (root.isHorizontal ? root.height : root.width)
  readonly property real fillSize: (root.isHorizontal ? root.width : root.height) * root.animValue

  Behavior on animValue {
    enabled: root.animate && !dragArea.pressed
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

  MouseArea {
    id: dragArea
    anchors.fill: parent
    anchors.topMargin: root.isHorizontal ? -root.hitPadding : 0
    anchors.bottomMargin: root.isHorizontal ? -root.hitPadding : 0
    anchors.leftMargin: root.isHorizontal ? 0 : -root.hitPadding
    anchors.rightMargin: root.isHorizontal ? 0 : -root.hitPadding
    enabled: root.interactive
    cursorShape: root.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor

    property real wheelAccum: 0

    function emitFromPos(pos: real): void {
      const span = Math.max(1, root.isHorizontal ? root.width : root.height);
      const ratio = root.isHorizontal
        ? Math.max(0.0, Math.min(1.0, pos / span))
        : Math.max(0.0, Math.min(1.0, 1.0 - (pos / span)));
      root.moved(ratio * root.maxValue);
    }

    onPressed: mouse => emitFromPos(root.isHorizontal ? mouse.x : mouse.y)
    onPositionChanged: mouse => {
      if (pressed)
        emitFromPos(root.isHorizontal ? mouse.x : mouse.y);
    }
    onWheel: wheel => {
      if (!root.interactive)
        return;
      wheel.accepted = true;
      const dy = wheel.angleDelta.y;
      if (dy === 0)
        return;
      if (wheelAccum * dy < 0)
        wheelAccum = 0;
      wheelAccum += dy;
      const notches = Math.trunc(wheelAccum / 120);
      if (notches === 0)
        return;
      wheelAccum -= notches * 120;
      const current = root.clampedValue * root.maxValue;
      const stepInv = root.wheelStep > 0 ? (1.0 / root.wheelStep) : 20;
      const next = Math.max(0.0, Math.min(root.maxValue, Math.round((current + notches * root.wheelStep) * stepInv) / stepInv));
      if (next !== current)
        root.moved(next);
    }
  }
}
