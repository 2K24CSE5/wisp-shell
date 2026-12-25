pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.configs

RowLayout {
  id: root

  property real winW: 0
  property real winH: 0

  property var colors: []
  property int selectedIndex: -1
  property string selectedColor: ""

  signal selected(string colorHex, int index)

  readonly property int sectionSpace: UserInterface.space(root.winW, root.winH, "section")
  readonly property int swatchHeight: UserInterface.size(root.winW, root.winH, "titleMedium")
  readonly property int checkIconSize: UserInterface.size(root.winW, root.winH, "labelLarge")

  spacing: root.sectionSpace

  Repeater {
    model: root.colors

    Rectangle {
      id: swatch
      required property string modelData
      required property int index

      readonly property string normalizedHex: modelData.toLowerCase()
      readonly property bool isSelected: root.selectedIndex >= 0 ? root.selectedIndex === index : (root.selectedColor.length > 0 && root.selectedColor.toLowerCase() === normalizedHex)

      Layout.fillWidth: true
      Layout.preferredHeight: root.swatchHeight
      radius: isSelected ? UserInterface.baseRadius : UserInterface.innerRadius
      color: modelData
      opacity: isSelected || swatchMouse.containsMouse ? 1.0 : 0.82
      scale: swatchMouse.pressed ? 0.94 : 1.0

      Behavior on radius {
        NumberAnimation {
          duration: Motion.durationShort
          easing.type: Easing.OutCubic
        }
      }

      Behavior on opacity {
        NumberAnimation {
          duration: Motion.durationMicro
          easing.type: Easing.OutCubic
        }
      }

      Behavior on scale {
        NumberAnimation {
          duration: Motion.durationMicro
          easing.type: Easing.OutCubic
        }
      }

      Text {
        anchors.centerIn: parent
        visible: swatch.isSelected
        text: "check"
        font.family: UserInterface.iconFont
        font.pixelSize: root.checkIconSize
        color: {
          const c = swatch.color;
          const lum = 0.299 * c.r + 0.587 * c.g + 0.114 * c.b;
          return lum > 0.55 ? "#111111" : "#ffffff";
        }
      }

      MouseArea {
        id: swatchMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.selected(swatch.modelData, swatch.index)
      }
    }
  }
}
