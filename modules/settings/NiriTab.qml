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

  readonly property int sectionIconSize: UserInterface.size(root.winW, root.winH, "bodyWide")
  readonly property int sectionTitleFontSize: UserInterface.size(root.winW, root.winH, "bodySmall")
  readonly property int rowIconSize: UserInterface.size(root.winW, root.winH, "bodyLarge")
  readonly property int rowTitleFontSize: UserInterface.size(root.winW, root.winH, "bodyCompact")
  readonly property int rowSubtitleFontSize: UserInterface.size(root.winW, root.winH, "labelMedium")

  ColumnLayout {
    id: layout
    anchors.fill: parent
    spacing: root.layoutSpace

    Item {
      id: niriBody
      Layout.fillWidth: true
      Layout.fillHeight: true

      ColumnLayout {
        id: layoutSection
        anchors {
          top: parent.top
          left: parent.left
          right: parent.right
        }
        spacing: root.sectionSpace

        RowLayout {
          id: sectionHeaderRow
          Layout.fillWidth: true
          spacing: root.sectionSpace

          Text {
            text: "space_dashboard"
            font.family: UserInterface.iconFont
            font.pixelSize: root.sectionIconSize
            color: Theme.text
          }

          Text {
            Layout.fillWidth: true
            text: "Layout"
            font.family: UserInterface.textFont
            font.pixelSize: root.sectionTitleFontSize
            font.weight: Font.DemiBold
            color: Theme.text
          }
        }

        Rectangle {
          id: layoutCard
          Layout.fillWidth: true
          radius: UserInterface.baseRadius
          color: Theme.surface
          implicitHeight: layoutCardLayout.implicitHeight + root.layoutSpace * 2

          ColumnLayout {
            id: layoutCardLayout
            anchors {
              fill: parent
              margins: root.layoutSpace
            }
            spacing: root.sectionSpace

            RowLayout {
              id: openMaximizedRow
              Layout.fillWidth: true
              Layout.preferredHeight: root.rowHeight
              spacing: root.sectionSpace

              Text {
                text: "open_in_full"
                font.family: UserInterface.iconFont
                font.pixelSize: root.rowIconSize
                color: Theme.text
              }

              ColumnLayout {
                Layout.fillWidth: true
                spacing: root.gutterSpace

                Text {
                  Layout.fillWidth: true
                  text: "Window Maximized"
                  elide: Text.ElideRight
                  font.family: UserInterface.textFont
                  font.pixelSize: root.rowTitleFontSize
                  font.weight: Font.DemiBold
                  color: Theme.text
                }

                Text {
                  Layout.fillWidth: true
                  text: "Open new windows maximized by default"
                  elide: Text.ElideRight
                  font.family: UserInterface.textFont
                  font.pixelSize: root.rowSubtitleFontSize
                  color: Theme.muted
                }
              }

              Toggle {
                winW: root.winW
                winH: root.winH
                checked: Boolean(Config.openWindowMaximized)
                onToggled: SettingsService.toggleOpenWindowMaximized()
              }
            }

            RowLayout {
              id: gapsRow
              Layout.fillWidth: true
              Layout.preferredHeight: root.rowHeight
              spacing: root.sectionSpace

              Text {
                text: "horizontal_distribute"
                font.family: UserInterface.iconFont
                font.pixelSize: root.rowIconSize
                color: Theme.text
              }

              ColumnLayout {
                Layout.fillWidth: true
                spacing: root.gutterSpace

                Text {
                  Layout.fillWidth: true
                  text: "Gaps"
                  elide: Text.ElideRight
                  font.family: UserInterface.textFont
                  font.pixelSize: root.rowTitleFontSize
                  font.weight: Font.DemiBold
                  color: Theme.text
                }

                Text {
                  Layout.fillWidth: true
                  text: "Adjust the spacing around windows"
                  elide: Text.ElideRight
                  font.family: UserInterface.textFont
                  font.pixelSize: root.rowSubtitleFontSize
                  color: Theme.muted
                }
              }

              Stepper {
                winW: root.winW
                winH: root.winH
                value: Config.layoutGap
                minValue: 0
                maxValue: 48
                onChanged: nextValue => SettingsService.setLayoutGap(nextValue)
              }
            }

            RowLayout {
              id: radiusRow
              Layout.fillWidth: true
              Layout.preferredHeight: root.rowHeight
              spacing: root.sectionSpace

              Text {
                text: "rounded_corner"
                font.family: UserInterface.iconFont
                font.pixelSize: root.rowIconSize
                color: Theme.text
              }

              ColumnLayout {
                Layout.fillWidth: true
                spacing: root.gutterSpace

                Text {
                  Layout.fillWidth: true
                  text: "Corner Radius"
                  elide: Text.ElideRight
                  font.family: UserInterface.textFont
                  font.pixelSize: root.rowTitleFontSize
                  font.weight: Font.DemiBold
                  color: Theme.text
                }

                Text {
                  Layout.fillWidth: true
                  text: "Adjust the corner radius of windows"
                  elide: Text.ElideRight
                  font.family: UserInterface.textFont
                  font.pixelSize: root.rowSubtitleFontSize
                  color: Theme.muted
                }
              }

              Stepper {
                winW: root.winW
                winH: root.winH
                value: Config.windowRadius
                minValue: 0
                maxValue: 28
                onChanged: nextValue => SettingsService.setWindowRadius(nextValue)
              }
            }
          }
        }
      }
    }
  }
}
