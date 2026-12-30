import QtQuick
import qs.configs

WheelHandler {
  id: root

  property Flickable view: null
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

  readonly property real maxContentY: view ? Math.max(0, view.contentHeight - view.height) : 0

  target: null
  acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
  orientation: Qt.Vertical

  function resolveView(): Flickable {
    if (root.view)
      return root.view;
    let p = root.parent;
    while (p) {
      if (p.contentY !== undefined && p.contentHeight !== undefined)
        return p;
      p = p.parent;
    }
    return null;
  }

  Component.onCompleted: {
    const targetView = root.resolveView();
    if (!targetView)
      return;
    root.view = targetView;
    targetView.clip = true;
    targetView.boundsBehavior = Flickable.StopAtBounds;
    targetView.interactive = false;
    targetView.transform = [edgeTranslate];
  }

  property Translate edgeTranslate: Translate {
    y: root.edgeOffset
  }

  Behavior on edgeOffset {
    NumberAnimation {
      duration: Motion.durationMicro
      easing.type: Easing.OutCubic
    }
  }

  property Timer edgeReleaseTimer: Timer {
    interval: Motion.durationMicro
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
    if (view && view.contentY > maxContentY) {
      view.contentY = maxContentY;
      scrollVelocity = 0;
    }
  }

  property FrameAnimation momentumAnim: FrameAnimation {
    running: root.view !== null && Math.abs(root.scrollVelocity) > root.minVelocity && root.maxContentY > 0
    onTriggered: {
      if (!root.view)
        return;
      const dt = Math.min(frameTime, 0.05);
      const nextY = root.view.contentY + root.scrollVelocity * dt;

      if (nextY <= 0) {
        root.view.contentY = 0;
        root.scrollVelocity = 0;
        return;
      }

      if (nextY >= root.maxContentY) {
        root.view.contentY = root.maxContentY;
        root.scrollVelocity = 0;
        return;
      }

      root.view.contentY = nextY;
      root.scrollVelocity *= Math.exp(-dt * root.frictionDecay);
    }
  }

  onWheel: event => {
    if (!root.view || root.maxContentY <= 0)
      return;

    const usesTouchpadDelta = event.pixelDelta.y !== 0;
    const rawDelta = usesTouchpadDelta ? event.pixelDelta.y : (event.angleDelta.y / root.wheelAngleStep) * root.wheelAngleStep;

    if (rawDelta === 0)
      return;

    const atTopAndPullingUp = rawDelta > 0 && root.view.contentY <= 0.5;
    const atBottomAndPullingDown = rawDelta < 0 && root.view.contentY >= (root.maxContentY - 0.5);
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
      root.view.contentY = root.clampContentY(root.view.contentY + stepY);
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
