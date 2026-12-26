pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.configs
import qs.components

RowLayout {
  id: root

  property real winW: 0
  property real winH: 0

  property string title: ""
  property string titleRole: "bodyMedium"

  default property alias trailing: trailingSlot.data

  signal backClicked

  readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property int actionSize: UserInterface.size(winW, winH, "titleLarge")
  readonly property int iconSize: UserInterface.size(winW, winH, "bodyLarge")
  readonly property int titleFontSize: UserInterface.size(winW, winH, titleRole)

  Layout.fillWidth: true
  spacing: root.sectionSpace

  IconButton {
    Layout.preferredWidth: root.actionSize
    Layout.preferredHeight: root.actionSize
    winW: root.winW
    winH: root.winH
    icon: "arrow_back"
    buttonSize: root.actionSize
    iconSize: root.iconSize
    onClicked: root.backClicked()
  }

  Text {
    Layout.fillWidth: true
    text: root.title
    font.family: UserInterface.textFont
    font.pixelSize: root.titleFontSize
    font.weight: Font.Bold
    color: Theme.text
    verticalAlignment: Text.AlignVCenter
  }

  RowLayout {
    id: trailingSlot
    spacing: root.sectionSpace
  }
}
