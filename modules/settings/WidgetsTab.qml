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

        ColumnLayout {
          id: positionSection
          Layout.fillWidth: true
          spacing: root.sectionSpace

          RowLayout {
            id: positionHeaderRow
            Layout.fillWidth: true
            spacing: root.sectionSpace

            Text {
              text: "vertical_align_center"
              font.family: UserInterface.iconFont
              font.pixelSize: root.sectionIconSize
              color: Theme.text
            }

            Text {
              Layout.fillWidth: true
              text: "Position"
              font.family: UserInterface.textFont
              font.pixelSize: root.sectionTitleFontSize
              font.weight: Font.DemiBold
              color: Theme.text
            }
          }

          Rectangle {
            id: positionCard
            Layout.fillWidth: true
            radius: UserInterface.baseRadius
            color: Theme.surface
            implicitHeight: positionCardLayout.implicitHeight + root.layoutSpace * 2

            ColumnLayout {
              id: positionCardLayout
              anchors {
                fill: parent
                margins: root.layoutSpace
              }
              spacing: root.sectionSpace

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
          }
        }

        ColumnLayout {
          id: behaviorSection
          Layout.fillWidth: true
          spacing: root.sectionSpace

          RowLayout {
            id: behaviorHeaderRow
            Layout.fillWidth: true
            spacing: root.sectionSpace

            Text {
              text: "widgets"
              font.family: UserInterface.iconFont
              font.pixelSize: root.sectionIconSize
              color: Theme.text
            }

            Text {
              Layout.fillWidth: true
              text: "Behavior"
              font.family: UserInterface.textFont
              font.pixelSize: root.sectionTitleFontSize
              font.weight: Font.DemiBold
              color: Theme.text
            }
          }

          Rectangle {
            id: behaviorCard
            Layout.fillWidth: true
            radius: UserInterface.baseRadius
            color: Theme.surface
            implicitHeight: behaviorCardLayout.implicitHeight + root.layoutSpace * 2

            ColumnLayout {
              id: behaviorCardLayout
              anchors {
                fill: parent
                margins: root.layoutSpace
              }
              spacing: root.sectionSpace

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
  }
}
