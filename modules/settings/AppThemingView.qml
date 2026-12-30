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

  ColumnLayout {
    anchors.fill: parent
    spacing: root.layoutSpace

    Header {
      winW: root.winW
      winH: root.winH
      title: "App Theming"
      onBackClicked: root.backClicked()
    }

    Flickable {
      id: appThemingFlick
      Layout.fillWidth: true
      Layout.fillHeight: true
      contentWidth: width
      contentHeight: pageColumn.implicitHeight
      clip: true

      SmoothScroll {
        view: appThemingFlick
      }

      ColumnLayout {
        id: pageColumn
        width: appThemingFlick.width
        spacing: root.layoutSpace

        SettingsSection {
          winW: root.winW
          winH: root.winH
          icon: "format_paint"
          title: "General"

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "color_lens"
            title: "Enable App Theming"
            subtitle: "Apply shell colors to all supported apps"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: Config.themeAppsEnabled
              onToggled: SettingsService.toggleThemeAppsEnabled()
            }
          }
        }

        SettingsSection {
          winW: root.winW
          winH: root.winH
          icon: "apps"
          title: "Apps"
          enabled: Config.themeAppsEnabled
          opacity: Config.themeAppsEnabled ? 1.0 : 0.45

          Behavior on opacity {
            NumberAnimation {
              duration: Motion.durationShort
              easing.type: Easing.OutCubic
            }
          }

          SettingsRow {
            visible: ThemeService.firefoxAvailable
            winW: root.winW
            winH: root.winH
            icon: "public"
            title: "Firefox"
            subtitle: "Apply shell colors to Firefox browser"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: Config.themeFirefox
              onToggled: SettingsService.toggleThemeFirefox()
            }
          }

          SettingsRow {
            visible: ThemeService.ghosttyAvailable
            winW: root.winW
            winH: root.winH
            icon: "terminal"
            title: "Ghostty"
            subtitle: "Apply shell colors to Ghostty terminal"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: Config.themeGhostty
              onToggled: SettingsService.toggleThemeGhostty()
            }
          }

          SettingsRow {
            visible: ThemeService.gtkAvailable
            winW: root.winW
            winH: root.winH
            icon: "palette"
            title: "GTK"
            subtitle: "Apply shell colors to GTK 3 & GTK 4 apps"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: Config.themeGtk
              onToggled: SettingsService.toggleThemeGtk()
            }
          }

          SettingsRow {
            visible: ThemeService.neovimAvailable
            winW: root.winW
            winH: root.winH
            icon: "edit_note"
            title: "Neovim"
            subtitle: "Apply shell colors to Neovim (works with any setup)"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: Config.themeNeovim
              onToggled: SettingsService.toggleThemeNeovim()
            }
          }

          SettingsRow {
            visible: ThemeService.qtAvailable
            winW: root.winW
            winH: root.winH
            icon: "widgets"
            title: "Qt"
            subtitle: "Apply shell colors to Qt 5 & Qt 6 apps"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: Config.themeQt
              onToggled: SettingsService.toggleThemeQt()
            }
          }

          SettingsRow {
            visible: ThemeService.starshipAvailable
            winW: root.winW
            winH: root.winH
            icon: "code"
            title: "Starship"
            subtitle: "Apply shell colors to Starship prompt"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: Config.themeStarship
              onToggled: SettingsService.toggleThemeStarship()
            }
          }

          SettingsRow {
            visible: ThemeService.vesktopAvailable
            winW: root.winW
            winH: root.winH
            icon: "forum"
            title: "Vesktop"
            subtitle: "Apply shell colors to Vesktop & Vencord"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: Config.themeVesktop
              onToggled: SettingsService.toggleThemeVesktop()
            }
          }

          SettingsRow {
            visible: ThemeService.vscodeAvailable
            winW: root.winW
            winH: root.winH
            icon: "integration_instructions"
            title: "VS Code"
            subtitle: "Sync Wisp Dark & Light theme extension"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: Config.themeVscode
              onToggled: SettingsService.toggleThemeVscode()
            }
          }
        }
      }
    }
  }
}
