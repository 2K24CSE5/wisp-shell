import QtQuick
import QtQuick.Layouts
import qs.configs
import qs.services
import qs.components

Rectangle {
  id: root

  property real winW: 0
  property real winH: 0
  property string icon: ""
  property string iconSource: ""
  property string title: ""
  property string subtitle: ""
  property color subtitleColor: Theme.muted

  default property alias control: controlSlot.data

  readonly property int rowHeight: UserInterface.size(winW, winH, "displaySmall")
  readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property int gutterSpace: UserInterface.space(winW, winH, "gutter")

  readonly property int rowIconSize: UserInterface.size(winW, winH, "bodyLarge")
  readonly property int rowTitleFontSize: UserInterface.size(winW, winH, "bodyCompact")
  readonly property int rowSubtitleFontSize: UserInterface.size(winW, winH, "labelMedium")
  readonly property bool highlighted: SettingsService.highlightedSettingKey.length > 0 && root.title.toLowerCase() === SettingsService.highlightedSettingKey.toLowerCase()

  Layout.fillWidth: true
  Layout.preferredHeight: rowHeight
  radius: UserInterface.baseRadius
  color: "transparent"

  Rectangle {
    anchors {
      fill: parent
      leftMargin: -root.gutterSpace * 2
      rightMargin: -root.gutterSpace * 2
    }
    radius: root.radius
    color: Theme.subtle
    opacity: root.highlighted ? 0.45 : 0.0

    Behavior on opacity {
      EffectAnimation {
        duration: Motion.durationMicro
      }
    }
  }

  RowLayout {
    anchors.fill: parent
    spacing: root.sectionSpace

    AppIcon {
      visible: root.iconSource.length > 0
      winW: root.winW
      winH: root.winH
      source: root.iconSource
      fallbackIcon: root.icon.length > 0 ? root.icon : "apps"
      size: root.rowIconSize
    }

    Text {
      visible: root.iconSource.length === 0 && root.icon.length > 0
      text: root.icon
      font.family: UserInterface.iconFont
      font.pixelSize: root.rowIconSize
      color: Theme.text
    }

    ColumnLayout {
      Layout.fillWidth: true
      spacing: root.gutterSpace

      Text {
        Layout.fillWidth: true
        text: root.title
        elide: Text.ElideRight
        font.family: UserInterface.textFont
        font.pixelSize: root.rowTitleFontSize
        font.weight: Font.DemiBold
        color: Theme.text
      }

      Text {
        Layout.fillWidth: true
        visible: root.subtitle.length > 0
        text: root.subtitle
        elide: Text.ElideRight
        font.family: UserInterface.textFont
        font.pixelSize: root.rowSubtitleFontSize
        color: root.subtitleColor
      }
    }

    RowLayout {
      id: controlSlot
      spacing: root.gutterSpace
    }
  }
}
