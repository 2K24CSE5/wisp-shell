pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.configs
import qs.services
import qs.components

Item {
  id: root

  property real winW: 0
  property real winH: 0

  signal backClicked

  readonly property int layoutSpace: UserInterface.space(winW, winH, "layout")
  readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property int rowHeight: UserInterface.size(winW, winH, "displaySmall")
  readonly property int actionButtonSize: UserInterface.size(winW, winH, "titleLarge")
  readonly property int actionIconSize: UserInterface.size(winW, winH, "bodyMedium")
  readonly property int subLabelFontSize: UserInterface.size(winW, winH, "labelMedium")

  Component.onCompleted: DefaultAppsService.refresh()

  ColumnLayout {
    anchors.fill: parent
    spacing: root.layoutSpace

    Header {
      winW: root.winW
      winH: root.winH
      title: "Default Apps"
      onBackClicked: root.backClicked()

      IconButton {
        Layout.preferredWidth: root.actionButtonSize
        Layout.preferredHeight: root.actionButtonSize
        winW: root.winW
        winH: root.winH
        icon: "refresh"
        buttonSize: root.actionButtonSize
        iconSize: root.actionIconSize
        backgroundColor: Theme.surfaceBackdrop
        inactiveHoverColor: Theme.subtleTint
        loading: DefaultAppsService.loading
        onClicked: DefaultAppsService.refresh()
      }
    }

    Flickable {
      id: defaultAppsFlick
      Layout.fillWidth: true
      Layout.fillHeight: true
      contentWidth: width
      contentHeight: pageCol.implicitHeight
      clip: true

      SmoothScroll {
        view: defaultAppsFlick
      }

      ColumnLayout {
        id: pageCol
        width: defaultAppsFlick.width
        spacing: root.layoutSpace

        SettingsSection {
          Layout.fillWidth: true
          winW: root.winW
          winH: root.winH
          icon: "apps"
          title: "Applications"

          Text {
            visible: DefaultAppsService.errorText.length > 0
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            text: DefaultAppsService.errorText
            font.family: UserInterface.textFont
            font.pixelSize: root.subLabelFontSize
            color: Theme.error
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "public"
            title: "Web Browser"
            subtitle: "Opens HTTP and HTTPS links"
            visible: DefaultAppsService.browserOptions.length > 0

            Selector {
              winW: root.winW
              winH: root.winH
              options: DefaultAppsService.browserOptions
              value: DefaultAppsService.browser
              onChanged: nextVal => DefaultAppsService.setBrowser(String(nextVal))
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "folder"
            title: "File Manager"
            subtitle: "Opens directories and local folders"
            visible: DefaultAppsService.fileManagerOptions.length > 0

            Selector {
              winW: root.winW
              winH: root.winH
              options: DefaultAppsService.fileManagerOptions
              value: DefaultAppsService.fileManager
              onChanged: nextVal => DefaultAppsService.setFileManager(String(nextVal))
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "edit_note"
            title: "Text Editor"
            subtitle: "Opens plain text files"
            visible: DefaultAppsService.editorOptions.length > 0

            Selector {
              winW: root.winW
              winH: root.winH
              options: DefaultAppsService.editorOptions
              value: DefaultAppsService.editor
              onChanged: nextVal => DefaultAppsService.setEditor(String(nextVal))
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "terminal"
            title: "Terminal"
            subtitle: "Preferred terminal emulator"
            visible: DefaultAppsService.terminalOptions.length > 0

            Selector {
              winW: root.winW
              winH: root.winH
              options: DefaultAppsService.terminalOptions
              value: DefaultAppsService.terminal
              onChanged: nextVal => DefaultAppsService.setTerminal(String(nextVal))
            }
          }

          EmptyState {
            visible: DefaultAppsService.ready
              && DefaultAppsService.browserOptions.length === 0
              && DefaultAppsService.fileManagerOptions.length === 0
              && DefaultAppsService.editorOptions.length === 0
              && DefaultAppsService.terminalOptions.length === 0
            Layout.fillWidth: true
            winW: root.winW
            winH: root.winH
            icon: "apps"
            title: "No compatible apps found"
          }
        }
      }
    }
  }
}
