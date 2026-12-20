pragma ComponentBehavior: Bound
import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.configs
import qs.services

Scope {
  id: root

  readonly property bool anyOverviewWidgetActive: Boolean(NiriService.overviewOpen)

  Variants {
    model: Quickshell.screens

    // qmllint disable uncreatable-type
    PanelWindow {
      id: widgetsWindow
      required property var modelData
      screen: modelData

      visible: root.anyOverviewWidgetActive || settingsWidget.visible || workspaceWidget.visible || quickSettingsWidget.visible || batteryWidget.visible || dateTimeWidget.visible

      WlrLayershell.layer: WlrLayer.Overlay
      WlrLayershell.namespace: "wisp-widgets"
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
      exclusionMode: ExclusionMode.Ignore

      anchors {
        top: true
        bottom: true
        left: true
        right: true
      }

      color: "transparent"

      readonly property int topLeftOffset: UserInterface.overviewInset(widgetsWindow.width, widgetsWindow.height, "margin", settingsWidget.size)
      readonly property int bottomRightOffset: UserInterface.overviewInset(widgetsWindow.width, widgetsWindow.height, "margin", quickSettingsWidget.widgetHeight)
      readonly property int widgetGap: UserInterface.space(widgetsWindow.width, widgetsWindow.height, "section") + batteryWidget.surfaceInset + quickSettingsWidget.surfaceInset

      property real cornerOffset: topLeftOffset
      property real quickCornerOffset: bottomRightOffset

      Behavior on cornerOffset {
        NumberAnimation {
          duration: Motion.durationWallpaper
          easing.type: Easing.Bezier
          easing.bezierCurve: Motion.expressiveEffects
        }
      }

      Behavior on quickCornerOffset {
        NumberAnimation {
          duration: Motion.durationWallpaper
          easing.type: Easing.Bezier
          easing.bezierCurve: Motion.expressiveEffects
        }
      }

      mask: Region {
        Region {
          item: settingsWidget.visible && settingsWidget.opacity > 0.05 ? settingsWidget : null
        }
        Region {
          item: workspaceWidget.visible && workspaceWidget.opacity > 0.05 ? workspaceWidget : null
        }
        Region {
          item: activeWindowWidget.visible && activeWindowWidget.opacity > 0.05 ? activeWindowWidget : null
        }
        Region {
          item: quickSettingsWidget.visible && quickSettingsWidget.opacity > 0.05 ? quickSettingsWidget : null
        }
        Region {
          item: batteryWidget.visible && batteryWidget.opacity > 0.05 ? batteryWidget : null
        }
        Region {
          item: dateTimeWidget.visible && dateTimeWidget.opacity > 0.05 ? dateTimeWidget : null
        }
        Region {
          item: launcherWidget.visible && launcherWidget.opacity > 0.05 ? launcherWidget : null
        }
      }

      SettingsWidget {
        id: settingsWidget
        winW: widgetsWindow.width
        winH: widgetsWindow.height
        anchors {
          top: parent.top
          left: parent.left
          topMargin: widgetsWindow.cornerOffset
          leftMargin: widgetsWindow.cornerOffset
        }
      }

      WorkspaceWidget {
        id: workspaceWidget
        winW: widgetsWindow.width
        winH: widgetsWindow.height
        anchors {
          verticalCenter: parent.verticalCenter
          left: parent.left
          leftMargin: widgetsWindow.cornerOffset
        }
      }

      DateTimeWidget {
        id: dateTimeWidget
        winW: widgetsWindow.width
        winH: widgetsWindow.height
        anchors {
          bottom: parent.bottom
          left: parent.left
          bottomMargin: widgetsWindow.cornerOffset
          leftMargin: widgetsWindow.cornerOffset
        }
      }

      ActiveWindowWidget {
        id: activeWindowWidget
        winW: widgetsWindow.width
        winH: widgetsWindow.height
        anchors {
          bottom: parent.bottom
          horizontalCenter: parent.horizontalCenter
          bottomMargin: 0
        }
      }

      BatteryWidget {
        id: batteryWidget
        winW: widgetsWindow.width
        winH: widgetsWindow.height
        anchors {
          bottom: parent.bottom
          right: parent.right
          bottomMargin: widgetsWindow.quickCornerOffset
          rightMargin: widgetsWindow.quickCornerOffset + (quickSettingsWidget.visible ? (quickSettingsWidget.widgetWidth + widgetsWindow.widgetGap) : 0)
        }
      }

      QuickSettingsWidget {
        id: quickSettingsWidget
        winW: widgetsWindow.width
        winH: widgetsWindow.height
        anchors {
          bottom: parent.bottom
          right: parent.right
          bottomMargin: widgetsWindow.quickCornerOffset
          rightMargin: widgetsWindow.quickCornerOffset
        }
      }

      LauncherWidget {
        id: launcherWidget
        winW: widgetsWindow.width
        winH: widgetsWindow.height
        anchors {
          verticalCenter: parent.verticalCenter
          right: parent.right
          rightMargin: widgetsWindow.cornerOffset
        }
      }
    }
  }
}
