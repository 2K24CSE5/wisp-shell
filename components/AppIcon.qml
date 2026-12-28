import QtQuick
import qs.configs

Item {
  id: root

  property real winW: 0
  property real winH: 0
  property string source: ""
  property string fallbackIcon: "apps"
  property bool forceFallback: false
  property real size: UserInterface.size(winW, winH, "bodyLarge")
  property real fallbackSize: size
  property color fallbackColor: Theme.text
  property int sourceScale: 2
  property bool asynchronous: true
  property bool mipmap: false

  readonly property bool showingImage: !forceFallback && source.length > 0 && iconImage.status === Image.Ready

  implicitWidth: size
  implicitHeight: size

  Image {
    id: iconImage
    anchors.centerIn: parent
    width: root.size
    height: root.size
    source: root.forceFallback ? "" : root.source
    sourceSize: Qt.size(Math.round(root.size * root.sourceScale), Math.round(root.size * root.sourceScale))
    fillMode: Image.PreserveAspectFit
    asynchronous: root.asynchronous
    cache: true
    smooth: true
    mipmap: root.mipmap
    visible: root.showingImage
  }

  Text {
    anchors.centerIn: parent
    visible: !root.showingImage
    text: root.fallbackIcon
    font.family: UserInterface.iconFont
    font.pixelSize: root.fallbackSize
    color: root.fallbackColor
  }
}
