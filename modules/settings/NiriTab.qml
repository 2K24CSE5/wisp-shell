import QtQuick
import QtQuick.Layouts
import qs.configs
import qs.services
import qs.components

Item {
  id: root

  property real winW: 0
  property real winH: 0

  readonly property int layoutSpace: UserInterface.layoutSpacing(root.winW, root.winH)
  readonly property int sectionGap: UserInterface.sectionGap(root.winW, root.winH)
  readonly property int gutter: UserInterface.gutterSize(root.winW, root.winH)
  readonly property int rowH: UserInterface.controlSize(root.winW, root.winH, "bar")
  readonly property int featuredIcon: UserInterface.iconSize(root.winW, root.winH, "featured")
  readonly property int mediumIcon: UserInterface.iconSize(root.winW, root.winH, "medium")
  readonly property int subhead: UserInterface.fontSize(root.winW, root.winH, "subhead")
  readonly property int subtitle: UserInterface.fontSize(root.winW, root.winH, "subtitle")
  readonly property int badge: UserInterface.fontSize(root.winW, root.winH, "badge")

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
        spacing: root.sectionGap

        RowLayout {
          id: sectionHeaderRow
          Layout.fillWidth: true
          spacing: root.sectionGap

          Text {
            text: "space_dashboard"
            font.family: UserInterface.iconFont
            font.pixelSize: root.featuredIcon
            color: Theme.text
          }

          Text {
            Layout.fillWidth: true
            text: "Layout"
            font.family: UserInterface.textFont
            font.pixelSize: root.subhead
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
            spacing: root.sectionGap

            RowLayout {
              id: openMaximizedRow
              Layout.fillWidth: true
              Layout.preferredHeight: root.rowH
              spacing: root.sectionGap

              Text {
                text: "open_in_full"
                font.family: UserInterface.iconFont
                font.pixelSize: root.mediumIcon
                color: Theme.text
              }

              ColumnLayout {
                Layout.fillWidth: true
                spacing: root.gutter

                Text {
                  Layout.fillWidth: true
                  text: "Window Maximized"
                  elide: Text.ElideRight
                  font.family: UserInterface.textFont
                  font.pixelSize: root.subtitle
                  font.weight: Font.DemiBold
                  color: Theme.text
                }

                Text {
                  Layout.fillWidth: true
                  text: "Open new windows maximized by default"
                  elide: Text.ElideRight
                  font.family: UserInterface.textFont
                  font.pixelSize: root.badge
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
              Layout.preferredHeight: root.rowH
              spacing: root.sectionGap

              Text {
                text: "horizontal_distribute"
                font.family: UserInterface.iconFont
                font.pixelSize: root.mediumIcon
                color: Theme.text
              }

              ColumnLayout {
                Layout.fillWidth: true
                spacing: root.gutter

                Text {
                  Layout.fillWidth: true
                  text: "Gaps"
                  elide: Text.ElideRight
                  font.family: UserInterface.textFont
                  font.pixelSize: root.subtitle
                  font.weight: Font.DemiBold
                  color: Theme.text
                }

                Text {
                  Layout.fillWidth: true
                  text: "Adjust the spacing around windows"
                  elide: Text.ElideRight
                  font.family: UserInterface.textFont
                  font.pixelSize: root.badge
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
              Layout.preferredHeight: root.rowH
              spacing: root.sectionGap

              Text {
                text: "rounded_corner"
                font.family: UserInterface.iconFont
                font.pixelSize: root.mediumIcon
                color: Theme.text
              }

              ColumnLayout {
                Layout.fillWidth: true
                spacing: root.gutter

                Text {
                  Layout.fillWidth: true
                  text: "Corner Radius"
                  elide: Text.ElideRight
                  font.family: UserInterface.textFont
                  font.pixelSize: root.subtitle
                  font.weight: Font.DemiBold
                  color: Theme.text
                }

                Text {
                  Layout.fillWidth: true
                  text: "Adjust the corner radius of windows"
                  elide: Text.ElideRight
                  font.family: UserInterface.textFont
                  font.pixelSize: root.badge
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
