import QtQuick
import QtQuick.Layouts
import qs.configs
import qs.services
import qs.components

Item {
  id: root

  property real winW: 0
  property real winH: 0

  readonly property int layoutSpace: UserInterface.space(winW, winH, "layout")
  readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property int gutterSpace: UserInterface.space(winW, winH, "gutter")

  readonly property int rowHeight: UserInterface.size(root.winW, root.winH, "displaySmall")

  readonly property int rowIconSize: UserInterface.size(root.winW, root.winH, "bodyLarge")
  readonly property int rowTitleFontSize: UserInterface.size(root.winW, root.winH, "bodyCompact")
  readonly property int rowSubtitleFontSize: UserInterface.size(root.winW, root.winH, "labelMedium")

  ColumnLayout {
    id: layout
    anchors.fill: parent
    spacing: root.layoutSpace

    Item {
      id: widgetsBody
      Layout.fillWidth: true
      Layout.fillHeight: true

      ColumnLayout {
        id: sectionsColumn
        anchors {
          top: parent.top
          left: parent.left
          right: parent.right
        }
        spacing: root.layoutSpace

        SettingsSection {
          winW: root.winW
          winH: root.winH
          icon: "vertical_align_center"
          title: "Position"

          RowLayout {
            id: widgetsPositionRow
            Layout.fillWidth: true
            Layout.preferredHeight: root.rowHeight
            spacing: root.sectionSpace

            Text {
              text: WidgetsService.desiredAtTop ? "align_vertical_top" : "align_vertical_bottom"
              font.family: UserInterface.iconFont
              font.pixelSize: root.rowIconSize
              color: Theme.text
            }

            ColumnLayout {
              Layout.fillWidth: true
              spacing: root.gutterSpace

              Text {
                Layout.fillWidth: true
                text: "Widgets Position"
                elide: Text.ElideRight
                font.family: UserInterface.textFont
                font.pixelSize: root.rowTitleFontSize
                font.weight: Font.DemiBold
                color: Theme.text
              }

              Text {
                Layout.fillWidth: true
                text: "Place clock, battery, and quick settings at top or bottom"
                elide: Text.ElideRight
                font.family: UserInterface.textFont
                font.pixelSize: root.rowSubtitleFontSize
                color: Theme.muted
              }
            }

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Top"
              rightText: "Bottom"
              checked: !WidgetsService.desiredAtTop
              enabled: !WidgetsService.positionSwapping
              onToggled: SettingsService.toggleWidgetsPosition()
            }
          }
        }

        SettingsSection {
          winW: root.winW
          winH: root.winH
          icon: "widgets"
          title: "Behavior"

          RowLayout {
            id: alwaysShowRow
            Layout.fillWidth: true
            Layout.preferredHeight: root.rowHeight
            spacing: root.sectionSpace

            Text {
              text: "dock_to_bottom"
              font.family: UserInterface.iconFont
              font.pixelSize: root.rowIconSize
              color: Theme.text
            }

            ColumnLayout {
              Layout.fillWidth: true
              spacing: root.gutterSpace

              Text {
                Layout.fillWidth: true
                text: "Always Show Widgets"
                elide: Text.ElideRight
                font.family: UserInterface.textFont
                font.pixelSize: root.rowTitleFontSize
                font.weight: Font.DemiBold
                color: Theme.text
              }

              Text {
                Layout.fillWidth: true
                text: "Dock widgets as a bar and reserve screen space"
                elide: Text.ElideRight
                font.family: UserInterface.textFont
                font.pixelSize: root.rowSubtitleFontSize
                color: Theme.muted
              }
            }

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: WidgetsService.alwaysShowWidgets
              onToggled: SettingsService.toggleAlwaysShowWidgets()
            }
          }
        }
      }
    }
  }
}
