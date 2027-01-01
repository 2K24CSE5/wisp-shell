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
  readonly property int rowHeight: UserInterface.size(winW, winH, "displaySmall")
  readonly property int actionButtonSize: UserInterface.size(winW, winH, "titleLarge")
  readonly property int actionIconSize: UserInterface.size(winW, winH, "bodyMedium")

  ColumnLayout {
    anchors.fill: parent
    spacing: root.layoutSpace

    Header {
      winW: root.winW
      winH: root.winH
      title: "Clipboard"
      titleRole: "bodyLarge"
      onBackClicked: root.backClicked()
    }

    Flickable {
      id: clipFlick
      Layout.fillWidth: true
      Layout.fillHeight: true
      contentWidth: width
      contentHeight: pageCol.implicitHeight
      clip: true

      SmoothScroll {
        view: clipFlick
      }

      ColumnLayout {
        id: pageCol
        width: clipFlick.width
        spacing: root.layoutSpace

        SettingsSection {
          Layout.fillWidth: true
          winW: root.winW
          winH: root.winH
          icon: "content_paste"
          title: "History"

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "history"
            title: "Save Clipboard History"
            subtitle: "Keep copied text for quick reuse"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: Config.clipboardHistoryEnabled
              onToggled: Config.toggle("clipboardHistoryEnabled")
            }
          }

          ExpandableSection {
            expanded: Config.clipboardHistoryEnabled
            targetHeight: root.rowHeight

            SettingsRow {
              Layout.preferredHeight: root.rowHeight
              winW: root.winW
              winH: root.winH
              icon: "format_list_numbered"
              title: "Clipboard History Limit"
              subtitle: "Maximum unpinned items to keep"

              Selector {
                winW: root.winW
                winH: root.winH
                value: Config.clipboardHistoryLimit
                minValue: 10
                maxValue: 200
                step: 10
                onChanged: nextVal => Config.set("clipboardHistoryLimit", Number(nextVal))
              }
            }
          }

          SettingsRow {
            enabled: ClipboardService.items.length > 0
            opacity: ClipboardService.items.length > 0 ? 1.0 : 0.45
            winW: root.winW
            winH: root.winH
            icon: "delete_sweep"
            title: "Clear Clipboard History"
            subtitle: ClipboardService.items.length > 0
              ? (ClipboardService.items.length + " saved clip" + (ClipboardService.items.length === 1 ? "" : "s"))
              : "No clipboard history yet"

            Behavior on opacity {
              EffectAnimation {
                duration: Motion.durationShort
              }
            }

            ConfirmActions {
              winW: root.winW
              winH: root.winH
              btnSize: root.actionButtonSize
              iconPx: root.actionIconSize
              confirmIconPx: root.actionIconSize
              idleIcon: ""
              idleText: "Clear"
              idleHoverColor: Theme.subtleTint
              actionEnabled: ClipboardService.items.length > 0
              onConfirmed: ClipboardService.clear()
            }
          }
        }
      }
    }
  }
}
