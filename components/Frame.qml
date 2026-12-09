import QtQuick
import QtQuick.Effects
import qs.configs

Item {
  id: root

  default property alias content: contentHost.data

  property int outerMargin: 0
  property int cornerRadius: UserInterface.baseRadius
  property color frameColor: Color.background
  property bool clipContent: true

  readonly property bool useRoundedMask: clipContent && cornerRadius > 0
  readonly property alias contentItem: contentHost

  anchors.fill: parent

  Component.onCompleted: {
    Motion.applyCurve(marginAnim, Motion.expressiveEffects);
    Motion.applyCurve(radiusAnim, Motion.expressiveEffects);
  }

  Behavior on outerMargin {
    NumberAnimation {
      id: marginAnim
      duration: Motion.durationMedium
    }
  }

  Behavior on cornerRadius {
    NumberAnimation {
      id: radiusAnim
      duration: Motion.durationMedium
    }
  }

  Rectangle {
    id: frameBox
    anchors.fill: parent
    anchors.margins: root.outerMargin
    radius: root.cornerRadius
    color: root.frameColor
    clip: root.clipContent

    Item {
      id: contentHost
      anchors.fill: parent
      transformOrigin: Item.Center
      opacity: root.useRoundedMask ? 0.0 : 1.0
    }

    Item {
      id: roundedMaskSource
      anchors.fill: parent
      visible: false
      layer.enabled: root.useRoundedMask
      layer.smooth: true

      Rectangle {
        anchors.fill: parent
        radius: root.cornerRadius
        color: "white"
      }
    }

    MultiEffect {
      id: cornerMaskEffect
      anchors.fill: parent
      visible: root.useRoundedMask
      source: contentHost
      maskEnabled: true
      maskSource: roundedMaskSource
      maskThresholdMin: 0.5
      maskSpreadAtMin: 1.0
    }
  }
}
