pragma ComponentBehavior: Bound
import QtQuick

ListView {
  id: root

  property real frictionDecay: 4
  property real wheelImpulseMultiplier: 5
  property real touchpadMoveMultiplier: 3
  property real touchpadFlingMultiplier: 42
  property real maxScrollVelocity: 5500
  property real wheelAngleStep: 120
  property real minVelocity: 4
  property real maxEdgeOffset: 16
  property real edgeResistance: 0.25
  property real touchpadEdgeScale: 3.0

  property real scrollVelocity: 0
  property real edgeOffset: 0

  readonly property real maxContentY: Math.max(0, contentHeight - height)

  clip: true
  boundsBehavior: Flickable.StopAtBounds
  interactive: false

  transform: Translate {
    y: root.edgeOffset
  }

  Behavior on edgeOffset {
    NumberAnimation {
      id: edgeReturnAnim
      duration: 160
      easing.type: Easing.OutCubic
    }
  }

  Timer {
    id: edgeReleaseTimer
    interval: 140
    repeat: false
    onTriggered: root.edgeOffset = 0
  }

  function applyEdgePull(direction: int, deltaMagnitude: real): void {
    root.scrollVelocity = 0;
    const step = deltaMagnitude * root.edgeResistance;
    const nextOffset = root.edgeOffset + direction * step;
    root.edgeOffset = Math.max(-root.maxEdgeOffset, Math.min(root.maxEdgeOffset, nextOffset));
    edgeReleaseTimer.restart();
  }

  function stopMomentum(): void {
    scrollVelocity = 0;
    edgeOffset = 0;
    edgeReleaseTimer.stop();
  }

  function clampContentY(y: real): real {
    return Math.max(0, Math.min(maxContentY, y));
  }

  onMaxContentYChanged: {
    if (contentY > maxContentY) {
      contentY = maxContentY;
      scrollVelocity = 0;
    }
  }

  FrameAnimation {
    id: momentumAnimation
    running: Math.abs(root.scrollVelocity) > root.minVelocity && root.maxContentY > 0
    onTriggered: {
      const dt = Math.min(frameTime, 0.05);
      const nextY = root.contentY + root.scrollVelocity * dt;

      if (nextY <= 0) {
        root.contentY = 0;
        root.scrollVelocity = 0;
        return;
      }

      if (nextY >= root.maxContentY) {
        root.contentY = root.maxContentY;
        root.scrollVelocity = 0;
        return;
      }

      root.contentY = nextY;
      root.scrollVelocity *= Math.exp(-dt * root.frictionDecay);
    }
  }

  WheelHandler {
    id: scrollWheelHandler
    target: null
    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad

    onWheel: event => {
      if (root.maxContentY <= 0)
        return;

      const usesTouchpadDelta = event.pixelDelta.y !== 0;
      const rawDelta = usesTouchpadDelta ? event.pixelDelta.y : (event.angleDelta.y / root.wheelAngleStep) * root.wheelAngleStep;

      if (rawDelta === 0)
        return;

      const atTopAndPullingUp = rawDelta > 0 && root.contentY <= 0.5;
      const atBottomAndPullingDown = rawDelta < 0 && root.contentY >= (root.maxContentY - 0.5);
      const edgeMagnitude = Math.abs(rawDelta) * (usesTouchpadDelta ? root.touchpadEdgeScale : 1.0);

      if (atTopAndPullingUp) {
        root.applyEdgePull(1, edgeMagnitude);
        event.accepted = true;
        return;
      }

      if (atBottomAndPullingDown) {
        root.applyEdgePull(-1, edgeMagnitude);
        event.accepted = true;
        return;
      }

      root.edgeOffset = 0;
      edgeReleaseTimer.stop();

      if (usesTouchpadDelta) {
        const stepY = -rawDelta * root.touchpadMoveMultiplier;
        root.contentY = root.clampContentY(root.contentY + stepY);
        const fling = stepY * root.touchpadFlingMultiplier;
        root.scrollVelocity = Math.max(-root.maxScrollVelocity, Math.min(root.maxScrollVelocity, fling));
      } else {
        const impulse = -rawDelta * root.wheelImpulseMultiplier;
        const sameDir = (impulse > 0 && root.scrollVelocity > 0) || (impulse < 0 && root.scrollVelocity < 0);
        const combined = sameDir ? (root.scrollVelocity * 0.65 + impulse) : impulse;
        root.scrollVelocity = Math.max(-root.maxScrollVelocity, Math.min(root.maxScrollVelocity, combined));
      }

      event.accepted = true;
    }
  }
}
