import QtQuick
import qs.configs
import qs.components

ListView {
  id: root

  property bool animationsEnabled: true
  property bool animationsReady: false

  clip: true

  function resetAnimations(): void {
    animationsReady = false;
    settleTimer.restart();
  }

  Component.onCompleted: {
    if (visible && animationsEnabled)
      settleTimer.restart();
  }

  onAnimationsEnabledChanged: {
    if (animationsEnabled && visible) {
      resetAnimations();
      Qt.callLater(() => root.forceLayout());
    } else {
      settleTimer.stop();
      animationsReady = false;
    }
  }

  onVisibleChanged: {
    if (visible && animationsEnabled) {
      resetAnimations();
      Qt.callLater(() => root.forceLayout());
    } else {
      settleTimer.stop();
      animationsReady = false;
    }
  }

  Timer {
    id: settleTimer
    interval: 350
    repeat: false
    onTriggered: {
      if (root.visible && root.animationsEnabled)
        root.animationsReady = true;
    }
  }

  move: Transition {
    enabled: root.animationsReady
    NumberAnimation {
      properties: "x,y"
      duration: Motion.durationShort
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveSpatial
    }
  }

  displaced: Transition {
    enabled: root.animationsReady
    NumberAnimation {
      properties: "x,y"
      duration: Motion.durationShort
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveSpatial
    }
  }

  add: Transition {
    enabled: root.animationsReady
    ParallelAnimation {
      EffectAnimation {
        property: "opacity"
        from: 0.0
        to: 1.0
      }
      SpatialAnimation {
        property: "scale"
        from: 0.94
        to: 1.0
      }
    }
  }

  remove: Transition {
    enabled: root.animationsReady
    ParallelAnimation {
      EffectAnimation {
        property: "opacity"
        to: 0.0
      }
      SpatialAnimation {
        property: "scale"
        to: 0.94
      }
    }
  }
}
