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
  readonly property string activeOpacityLabel: Number(Theme.activeBlur.backdrop).toFixed(2)
  readonly property bool appsEnabled: Boolean(Config.blurEnabled) && Boolean(Config.blurAppsEnabled)

  ColumnLayout {
    anchors.fill: parent
    spacing: root.layoutSpace

    Header {
      winW: root.winW
      winH: root.winH
      title: "App Blur"
      onBackClicked: root.backClicked()
    }

    Flickable {
      id: appBlurFlick
      Layout.fillWidth: true
      Layout.fillHeight: true
      contentWidth: width
      contentHeight: pageColumn.implicitHeight
      clip: true

      SmoothScroll {
        view: appBlurFlick
      }

      ColumnLayout {
        id: pageColumn
        width: appBlurFlick.width
        spacing: root.layoutSpace

        SettingsSection {
          winW: root.winW
          winH: root.winH
          icon: "blur_on"
          title: "General"
          enabled: Boolean(Config.blurEnabled)
          opacity: Boolean(Config.blurEnabled) ? 1.0 : 0.45

          Behavior on opacity {
            EffectAnimation {}
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "apps"
            title: "Enable App Blur"
            subtitle: "Sync opacity and native blur for supported apps"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: Boolean(Config.blurAppsEnabled)
              onToggled: Config.toggle("blurAppsEnabled")
            }
          }
        }

        SettingsSection {
          winW: root.winW
          winH: root.winH
          icon: "apps"
          title: "Apps"
          enabled: root.appsEnabled
          opacity: root.appsEnabled ? 1.0 : 0.45

          Behavior on opacity {
            EffectAnimation {}
          }

          SettingsRow {
            visible: ThemeService.ghosttyAvailable
            winW: root.winW
            winH: root.winH
            icon: "terminal"
            title: "Ghostty"
            subtitle: root.appsEnabled && Config.blurGhostty ? ("Synced opacity " + root.activeOpacityLabel + " · " + Config.blurStyle) : "Apply blur and preset opacity to Ghostty"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: Boolean(Config.blurGhostty)
              onToggled: Config.toggle("blurGhostty")
            }
          }
        }
      }
    }
  }
}
