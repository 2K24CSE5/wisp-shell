pragma Singleton
import Quickshell
import QtQuick

Singleton {
  id: root

  readonly property string wallpaper: ""
  readonly property string iconFont: "Material Symbols Rounded"
  readonly property string textFont: "Exo 2"
  readonly property bool isDark: true
  readonly property int baseRadius: 12
}
