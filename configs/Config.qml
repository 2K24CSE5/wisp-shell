pragma Singleton
import Quickshell
import QtQuick

Singleton {
  id: root

  property string wallpaper: ""
  property string iconFont: "Material Symbols Rounded"
  property string textFont: "Exo 2"
  property bool isDark: true
  property int baseRadius: 12
}
