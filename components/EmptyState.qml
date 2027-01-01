import QtQuick
import QtQuick.Layouts
import qs.configs

ColumnLayout {
  id: root

  property real winW: 0
  property real winH: 0
  property string icon: ""
  property string title: ""
  property string subtitle: ""
  property real iconSize: UserInterface.size(winW, winH, "titleLarge")
  property real titleSize: UserInterface.size(winW, winH, "bodyLarge")
  property real subtitleSize: UserInterface.size(winW, winH, "labelMedium")
  property color iconColor: Theme.muted
  property color titleColor: Theme.text
  property color subtitleColor: Theme.muted
  readonly property real sectionSpace: UserInterface.space(winW, winH, "section")

  spacing: root.sectionSpace

  Text {
    visible: root.icon.length > 0
    Layout.fillWidth: true
    Layout.alignment: Qt.AlignHCenter
    horizontalAlignment: Text.AlignHCenter
    text: root.icon
    font.family: UserInterface.iconFont
    font.pixelSize: root.iconSize
    color: root.iconColor
  }

  Text {
    visible: root.title.length > 0
    Layout.fillWidth: true
    Layout.alignment: Qt.AlignHCenter
    horizontalAlignment: Text.AlignHCenter
    wrapMode: Text.WordWrap
    text: root.title
    font.family: UserInterface.textFont
    font.pixelSize: root.titleSize
    font.weight: Font.DemiBold
    color: root.titleColor
  }

  Text {
    visible: root.subtitle.length > 0
    Layout.fillWidth: true
    Layout.alignment: Qt.AlignHCenter
    horizontalAlignment: Text.AlignHCenter
    wrapMode: Text.WordWrap
    text: root.subtitle
    font.family: UserInterface.textFont
    font.pixelSize: root.subtitleSize
    color: root.subtitleColor
  }
}
