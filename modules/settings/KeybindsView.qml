pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.configs
import qs.components

Item {
  id: root

  property real winW: 0
  property real winH: 0

  signal backClicked

  readonly property int layoutSpace: UserInterface.space(winW, winH, "layout")
  readonly property int sectionSpace: UserInterface.space(winW, winH, "section")

  readonly property int headerActionSize: UserInterface.size(winW, winH, "titleLarge")
  readonly property int headerIconSize: UserInterface.size(winW, winH, "bodyLarge")
  readonly property int headerFontSize: UserInterface.size(winW, winH, "bodyMedium")

  readonly property int keyHeight: UserInterface.size(winW, winH, "titleMedium")
  readonly property int keyFontSize: UserInterface.size(winW, winH, "labelLarge")

  readonly property var keybindGroups: [
    {
      title: "Shell",
      icon: "dashboard",
      items: [
        {
          icon: "search",
          title: "Launcher",
          subtitle: "Toggle application launcher",
          keys: "Mod + L"
        },
        {
          icon: "settings",
          title: "Settings",
          subtitle: "Toggle settings window",
          keys: "Mod + S"
        },
        {
          icon: "notifications",
          title: "Notification",
          subtitle: "Toggle notification center",
          keys: "Mod + N"
        },
        {
          icon: "tune",
          title: "Quick Settings",
          subtitle: "Toggle quick settings panel",
          keys: "Mod + ,"
        },
        {
          icon: "battery_full",
          title: "Battery",
          subtitle: "Toggle battery panel",
          keys: "Mod + B"
        },
        {
          icon: "calendar_month",
          title: "Calendar",
          subtitle: "Toggle calendar panel",
          keys: "Mod + C"
        }
      ]
    },
    {
      title: "Windows & Workspaces",
      icon: "space_dashboard",
      items: [
        {
          icon: "terminal",
          title: "Terminal",
          subtitle: "Open Ghostty terminal",
          keys: "Mod + T"
        },
        {
          icon: "close",
          title: "Close Window",
          subtitle: "Close the focused window",
          keys: "Mod + Q"
        },
        {
          icon: "grid_view",
          title: "Overview",
          subtitle: "Toggle workspace overview",
          keys: "Mod + O"
        },
        {
          icon: "arrow_back",
          title: "Focus Left",
          subtitle: "Focus previous column",
          keys: "Mod + Left"
        },
        {
          icon: "arrow_forward",
          title: "Focus Right",
          subtitle: "Focus next column",
          keys: "Mod + Right"
        },
        {
          icon: "arrow_upward",
          title: "Workspace Up",
          subtitle: "Switch to previous workspace",
          keys: "Mod + PgUp"
        },
        {
          icon: "arrow_downward",
          title: "Workspace Down",
          subtitle: "Switch to next workspace",
          keys: "Mod + PgDn"
        },
        {
          icon: "screenshot_monitor",
          title: "Screenshot",
          subtitle: "Capture a screenshot",
          keys: "Print"
        }
      ]
    }
  ]

  ColumnLayout {
    anchors.fill: parent
    spacing: root.layoutSpace

    RowLayout {
      Layout.fillWidth: true
      spacing: root.sectionSpace

      IconButton {
        Layout.preferredWidth: root.headerActionSize
        Layout.preferredHeight: root.headerActionSize
        winW: root.winW
        winH: root.winH
        icon: "arrow_back"
        buttonSize: root.headerActionSize
        iconSize: root.headerIconSize
        onClicked: root.backClicked()
      }

      Text {
        Layout.fillWidth: true
        text: "Keybinds"
        font.family: UserInterface.textFont
        font.pixelSize: root.headerFontSize
        font.weight: Font.Bold
        color: Theme.text
        verticalAlignment: Text.AlignVCenter
      }
    }

    Flickable {
      Layout.fillWidth: true
      Layout.fillHeight: true
      contentWidth: width
      contentHeight: pageColumn.implicitHeight
      clip: true

      SmoothScroll {}

      ColumnLayout {
        id: pageColumn
        width: parent.width
        spacing: root.layoutSpace

        Repeater {
          model: root.keybindGroups

          SettingsSection {
            id: groupSection
            required property var modelData

            winW: root.winW
            winH: root.winH
            icon: modelData.icon
            title: modelData.title

            Repeater {
              model: groupSection.modelData.items

              SettingsRow {
                required property var modelData

                winW: root.winW
                winH: root.winH
                icon: modelData.icon
                title: modelData.title
                subtitle: modelData.subtitle

                Rectangle {
                  implicitWidth: keyLabel.implicitWidth + root.sectionSpace * 2
                  Layout.preferredHeight: root.keyHeight
                  radius: UserInterface.baseRadius
                  color: Theme.overlay

                  Text {
                    id: keyLabel
                    anchors.centerIn: parent
                    text: modelData.keys
                    font.family: UserInterface.textFont
                    font.pixelSize: root.keyFontSize
                    font.weight: Font.DemiBold
                    color: Theme.text
                  }
                }
              }
            }
          }
        }
      }
    }
  }
}
