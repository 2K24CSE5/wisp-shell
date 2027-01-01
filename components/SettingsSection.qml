import QtQuick
import QtQuick.Layouts
import qs.configs
import qs.services
import qs.components

ColumnLayout {
  id: root

  property real winW: 0
  property real winH: 0
  property string icon: ""
  property string title: ""
  property bool highlightable: false
  property Component headerAction: null

  default property alias content: cardContent.data

  readonly property int layoutSpace: UserInterface.space(winW, winH, "layout")
  readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property int sectionIconSize: UserInterface.size(winW, winH, "bodyWide")
  readonly property int sectionTitleFontSize: UserInterface.size(winW, winH, "bodySmall")
  readonly property bool highlighted: root.highlightable && SettingsService.highlightedSettingKey.length > 0 && root.title.toLowerCase() === SettingsService.highlightedSettingKey.toLowerCase()

  Layout.fillWidth: true
  spacing: sectionSpace

  RowLayout {
    Layout.fillWidth: true
    visible: root.icon.length > 0 || root.title.length > 0
    spacing: root.sectionSpace

    WispLogo {
      visible: root.icon === "wisp"
      screenWidth: root.winW
      screenHeight: root.winH
      iconSizePx: root.sectionIconSize
      iconColor: Theme.text
    }

    Text {
      visible: root.icon.length > 0 && root.icon !== "wisp"
      text: root.icon
      font.family: UserInterface.iconFont
      font.pixelSize: root.sectionIconSize
      color: Theme.text
    }

    Text {
      Layout.fillWidth: true
      visible: root.title.length > 0
      text: root.title
      elide: Text.ElideRight
      font.family: UserInterface.textFont
      font.pixelSize: root.sectionTitleFontSize
      font.weight: Font.DemiBold
      color: Theme.text
    }

    Loader {
      active: root.headerAction !== null
      visible: active
      sourceComponent: root.headerAction
    }
  }

  Rectangle {
    Layout.fillWidth: true
    radius: UserInterface.baseRadius
    color: Theme.surfaceBackdrop
    implicitHeight: cardContent.implicitHeight + root.layoutSpace * 2

    Rectangle {
      anchors.fill: parent
      radius: parent.radius
      color: Theme.subtle
      opacity: root.highlighted ? 0.45 : 0.0

      Behavior on opacity {
        EffectAnimation {
          duration: Motion.durationMicro
        }
      }
    }

    ColumnLayout {
      id: cardContent
      anchors {
        fill: parent
        margins: root.layoutSpace
      }
      spacing: root.sectionSpace
    }
  }
}
