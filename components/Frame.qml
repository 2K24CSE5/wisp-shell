import QtQuick
import qs.configs

Item {
  id: root

  default property alias content: contentContainer.data

  property int outerMargin: 0
  property int cornerRadius: UserInterface.baseRadius
  property color frameColor: Color.background
  property bool clipContent: true

  readonly property alias contentItem: contentContainer

  anchors.fill: parent

  Rectangle {
    id: frameBox
    anchors.fill: parent
    anchors.margins: root.outerMargin
    radius: root.cornerRadius
    color: root.frameColor
    clip: root.clipContent

    Item {
      id: contentContainer
      anchors.fill: parent
      transformOrigin: Item.Center
    }
  }
}
