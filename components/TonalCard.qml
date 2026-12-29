import QtQuick
import QtQuick.Layouts
import qs.configs

Rectangle {
  id: root

  property real winW: 0
  property real winH: 0
  property real padX: UserInterface.space(winW, winH, "layout")
  property real padY: UserInterface.space(winW, winH, "section")
  property real contentSpacing: UserInterface.space(winW, winH, "gutter")
  default property alias content: body.data

  Layout.fillWidth: true
  radius: UserInterface.baseRadius
  color: Theme.surface
  implicitHeight: body.implicitHeight + (padY * 2)

  ColumnLayout {
    id: body
    anchors {
      left: parent.left
      right: parent.right
      verticalCenter: parent.verticalCenter
      leftMargin: root.padX
      rightMargin: root.padX
    }
    spacing: root.contentSpacing
  }
}
