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
  readonly property int iconSize: UserInterface.size(winW, winH, "bodyLarge")
  readonly property int rowHeight: UserInterface.size(winW, winH, "displaySmall")
  readonly property int actionButtonSize: UserInterface.size(winW, winH, "titleLarge")
  readonly property int actionIconSize: UserInterface.size(winW, winH, "bodyMedium")
  readonly property int subLabelFontSize: UserInterface.size(winW, winH, "labelMedium")

  Connections {
    target: SettingsService
    function onTabSubViewsChanged() {
      if (!SettingsService.tabSubView("system") && viewStack.showingSubView)
        viewStack.pop();
    }
  }

  ViewStack {
    id: viewStack
    anchors.fill: parent
    winW: root.winW
    winH: root.winH

    Component.onCompleted: {
      const saved = SettingsService.tabSubView("system");
      if (saved.length > 0)
        push(saved);
    }

    onActiveSubViewChanged: {
      SettingsService.setTabSubView("system", activeSubView ? subViewSource : "");
    }

    Flickable {
      id: systemBody
      anchors.fill: parent
      clip: true
      contentWidth: width
      contentHeight: sectionsColumn.implicitHeight
      boundsBehavior: Flickable.StopAtBounds

      SmoothScroll {
        view: systemBody
      }

      ColumnLayout {
        id: sectionsColumn
        width: systemBody.width
        spacing: root.layoutSpace

        SettingsSection {
          Layout.fillWidth: true
          winW: root.winW
          winH: root.winH
          icon: "tune"
          title: "Preferences"

          Item {
            Layout.fillWidth: true
            Layout.preferredHeight: root.rowHeight

            InteractiveSurface {
              anchors {
                fill: parent
                leftMargin: -root.sectionSpace
                rightMargin: -root.sectionSpace
              }
              radius: UserInterface.baseRadius
              color: "transparent"
              hoverColor: Theme.subtleTint
              rippleColor: Theme.primary
              pressedScale: 0.99
              interactive: !viewStack.showingSubView
              onClicked: viewStack.push(Qt.resolvedUrl("DateTimeView.qml"))

              SettingsRow {
                anchors {
                  fill: parent
                  leftMargin: root.sectionSpace
                  rightMargin: root.sectionSpace
                }
                winW: root.winW
                winH: root.winH
                icon: "schedule"
                title: "Date & Time"
                subtitle: "Time zone, clock format, seconds, week numbers, and holidays"

                Text {
                  text: "chevron_right"
                  font.family: UserInterface.iconFont
                  font.pixelSize: root.iconSize
                  color: Theme.muted
                }
              }
            }
          }

          Item {
            Layout.fillWidth: true
            Layout.preferredHeight: root.rowHeight

            InteractiveSurface {
              anchors {
                fill: parent
                leftMargin: -root.sectionSpace
                rightMargin: -root.sectionSpace
              }
              radius: UserInterface.baseRadius
              color: "transparent"
              hoverColor: Theme.subtleTint
              rippleColor: Theme.primary
              pressedScale: 0.99
              interactive: !viewStack.showingSubView
              onClicked: viewStack.push(Qt.resolvedUrl("DefaultAppsView.qml"))

              SettingsRow {
                anchors {
                  fill: parent
                  leftMargin: root.sectionSpace
                  rightMargin: root.sectionSpace
                }
                winW: root.winW
                winH: root.winH
                icon: "apps"
                title: "Default Apps"
                subtitle: "Browser, file manager, text editor, and terminal"

                Text {
                  text: "chevron_right"
                  font.family: UserInterface.iconFont
                  font.pixelSize: root.iconSize
                  color: Theme.muted
                }
              }
            }
          }

          Item {
            Layout.fillWidth: true
            Layout.preferredHeight: root.rowHeight

            InteractiveSurface {
              anchors {
                fill: parent
                leftMargin: -root.sectionSpace
                rightMargin: -root.sectionSpace
              }
              radius: UserInterface.baseRadius
              color: "transparent"
              hoverColor: Theme.subtleTint
              rippleColor: Theme.primary
              pressedScale: 0.99
              interactive: !viewStack.showingSubView
              onClicked: viewStack.push(Qt.resolvedUrl("StartupAppsView.qml"))

              SettingsRow {
                anchors {
                  fill: parent
                  leftMargin: root.sectionSpace
                  rightMargin: root.sectionSpace
                }
                winW: root.winW
                winH: root.winH
                icon: "rocket_launch"
                title: "Startup Apps"
                subtitle: "Commands launched automatically with Niri"

                Text {
                  text: "chevron_right"
                  font.family: UserInterface.iconFont
                  font.pixelSize: root.iconSize
                  color: Theme.muted
                }
              }
            }
          }

          Item {
            Layout.fillWidth: true
            Layout.preferredHeight: root.rowHeight

            InteractiveSurface {
              anchors {
                fill: parent
                leftMargin: -root.sectionSpace
                rightMargin: -root.sectionSpace
              }
              radius: UserInterface.baseRadius
              color: "transparent"
              hoverColor: Theme.subtleTint
              rippleColor: Theme.primary
              pressedScale: 0.99
              interactive: !viewStack.showingSubView
              onClicked: viewStack.push(Qt.resolvedUrl("ClipboardView.qml"))

              SettingsRow {
                anchors {
                  fill: parent
                  leftMargin: root.sectionSpace
                  rightMargin: root.sectionSpace
                }
                winW: root.winW
                winH: root.winH
                icon: "content_paste"
                title: "Clipboard"
                subtitle: "History limit, toggle, and clear saved clips"

                Text {
                  text: "chevron_right"
                  font.family: UserInterface.iconFont
                  font.pixelSize: root.iconSize
                  color: Theme.muted
                }
              }
            }
          }

          Item {
            Layout.fillWidth: true
            Layout.preferredHeight: root.rowHeight

            InteractiveSurface {
              anchors {
                fill: parent
                leftMargin: -root.sectionSpace
                rightMargin: -root.sectionSpace
              }
              radius: UserInterface.baseRadius
              color: "transparent"
              hoverColor: Theme.subtleTint
              rippleColor: Theme.primary
              pressedScale: 0.99
              interactive: !viewStack.showingSubView
              onClicked: viewStack.push(Qt.resolvedUrl("AboutTab.qml"))

              SettingsRow {
                anchors {
                  fill: parent
                  leftMargin: root.sectionSpace
                  rightMargin: root.sectionSpace
                }
                winW: root.winW
                winH: root.winH
                icon: "info"
                title: "About"
                subtitle: "System, hardware, and version details"

                Text {
                  text: "chevron_right"
                  font.family: UserInterface.iconFont
                  font.pixelSize: root.iconSize
                  color: Theme.muted
                }
              }
            }
          }
        }

        SettingsSection {
          Layout.fillWidth: true
          winW: root.winW
          winH: root.winH
          icon: "build"
          title: "Shell & Compositor"

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "sync"
            title: "Reload Niri Config"
            subtitle: ShellService.niriStatusText.length > 0
              ? ShellService.niriStatusText
              : "Validate and reload config.kdl"
            subtitleColor: ShellService.niriStatusError ? Theme.error : (ShellService.niriStatusText.length > 0 ? Theme.primary : Theme.muted)

            IconButton {
              Layout.preferredWidth: root.actionButtonSize
              Layout.preferredHeight: root.actionButtonSize
              winW: root.winW
              winH: root.winH
              icon: "refresh"
              buttonSize: root.actionButtonSize
              iconSize: root.actionIconSize
              backgroundColor: Theme.overlayBackdrop
              inactiveHoverColor: Theme.subtleTint
              loading: ShellService.reloadingNiri
              onClicked: ShellService.reloadNiri()
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "restart_alt"
            title: "Restart Wisp"
            subtitle: "Reload shell QML and services"

            ConfirmActions {
              winW: root.winW
              winH: root.winH
              btnSize: root.actionButtonSize
              iconPx: root.actionIconSize
              confirmIconPx: root.actionIconSize
              idleIcon: ""
              idleText: "Restart"
              confirmColor: Theme.primaryBackdrop
              idleHoverColor: Theme.subtleTint
              actionEnabled: !SettingsService.restarting
              onConfirmed: SettingsService.restartShell()
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "settings_backup_restore"
            title: "Reset Settings"
            subtitle: "Restore all Wisp preferences to defaults"

            ConfirmActions {
              winW: root.winW
              winH: root.winH
              btnSize: root.actionButtonSize
              iconPx: root.actionIconSize
              confirmIconPx: root.actionIconSize
              idleIcon: ""
              idleText: "Reset"
              idleHoverColor: Theme.subtleTint
              onConfirmed: SettingsService.resetSettings()
            }
          }
        }
      }
    }
  }
}
