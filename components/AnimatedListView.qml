import QtQuick
import qs.components

ListView {
  id: root

  clip: true

  move: Transition {
    SpatialAnimation {
      properties: "x,y"
    }
  }

  add: Transition {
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

  displaced: Transition {
    SpatialAnimation {
      properties: "x,y"
    }
  }
}
