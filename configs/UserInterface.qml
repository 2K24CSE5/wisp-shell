pragma Singleton
import Quickshell
import QtQuick

Singleton {
  id: root

  readonly property string iconFont: Config.iconFont
  readonly property string textFont: Config.textFont
  readonly property int baseRadius: Config.baseRadius
  readonly property int surfaceRadius: Math.round(baseRadius * 1.35)
  readonly property int overlayRadius: Math.round(baseRadius * 0.85)
}
