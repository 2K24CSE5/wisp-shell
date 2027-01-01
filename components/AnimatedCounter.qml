import QtQuick
import qs.configs
import qs.components

Text {
  id: root

  property real value: 0
  property real displayValue: root.value
  property int duration: Motion.durationShort
  property var formatter: null

  Behavior on displayValue {
    EffectAnimation {
      duration: root.duration
    }
  }

  text: root.formatter ? root.formatter(root.displayValue) : String(Math.round(root.displayValue))
  font.family: UserInterface.textFont
  font.features: ({ "tnum": 1 })
  color: Theme.text
}
