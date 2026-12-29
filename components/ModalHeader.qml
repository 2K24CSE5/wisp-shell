import QtQuick
import QtQuick.Layouts
import qs.configs

RowLayout {
  id: root

  property real winW: 0
  property real winH: 0
  property string title: ""
  property real fontSize: UserInterface.size(winW, winH, "bodyLarge")
  property color textColor: Theme.text
  default property alias trailing: trailingSlot.data

  Layout.fillWidth: true
  spacing: UserInterface.space(winW, winH, "section")

  Text {
    Layout.fillWidth: true
    text: root.title
    font.family: UserInterface.textFont
    font.pixelSize: root.fontSize
    font.weight: Font.Bold
    color: root.textColor
    elide: Text.ElideRight
    verticalAlignment: Text.AlignVCenter
    Layout.alignment: Qt.AlignVCenter
  }

  RowLayout {
    id: trailingSlot
    spacing: UserInterface.space(root.winW, root.winH, "gutter")
    visible: children.length > 0
    Layout.alignment: Qt.AlignVCenter
  }
}
