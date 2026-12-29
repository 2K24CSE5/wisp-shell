pragma ComponentBehavior: Bound
import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.configs
import qs.components
import qs.services

Scope {
  id: root

  Variants {
    model: Quickshell.screens

    // qmllint disable uncreatable-type
    PanelWindow {
      id: widgetsWindow
      required property var modelData
      screen: modelData
      color: "transparent"

      visible: WidgetsService.overviewOpen || settingsWidget.visible || notificationWidget.visible || workspaceWidget.visible || activeWindowWidget.visible || quickSettingsWidget.visible || batteryWidget.visible || trayWidget.visible || privacyWidget.visible || calendarWidget.visible || launcherWidget.visible || mediaWidget.visible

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

      readonly property bool atTop: WidgetsService.widgetsAtTop

      property real cornerOffset: WidgetsService.cornerOffsetFor(width, height, settingsWidget.size)
      property real quickCornerOffset: WidgetsService.cornerOffsetFor(width, height, quickSettingsWidget.widgetHeight)
      property real mediaCornerOffset: WidgetsService.cornerOffsetFor(width, height, mediaWidget.widgetHeight)

      readonly property int widgetGap: WidgetsService.widgetGapFor(width, height, batteryWidget.surfaceInset, quickSettingsWidget.surfaceInset)
      readonly property int verticalMargin: Math.round(quickCornerOffset)
      readonly property int clockLeftMargin: Math.round(cornerOffset)
      readonly property int privacyRightMargin: WidgetsService.privacyRightMarginFor(verticalMargin, quickSettingsWidget.widgetWidth, widgetGap)
      readonly property int batteryRightMargin: WidgetsService.batteryRightMarginFor(privacyRightMargin, privacyWidget.available ? privacyWidget.widgetWidth : 0, privacyWidget.available ? widgetGap : 0)
      readonly property int trayRightMargin: WidgetsService.trayRightMarginFor(batteryRightMargin, batteryWidget.available ? batteryWidget.widgetWidth : 0, batteryWidget.available ? widgetGap : 0)

      Behavior on cornerOffset {
        EffectAnimation {
          duration: Motion.durationWallpaper
}
      }

      Behavior on quickCornerOffset {
        EffectAnimation {
          duration: Motion.durationWallpaper
}
      }

      Behavior on mediaCornerOffset {
        EffectAnimation {
          duration: Motion.durationWallpaper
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
          item: trayWidget.visible && trayWidget.opacity > 0.05 ? trayWidget : null
        }
        Region {
          item: privacyWidget.visible && privacyWidget.opacity > 0.05 ? privacyWidget : null
        }
        Region {
          item: calendarWidget.visible && calendarWidget.opacity > 0.05 ? calendarWidget : null
        }
        Region {
          item: launcherWidget.visible && launcherWidget.opacity > 0.05 ? launcherWidget : null
        }
        Region {
          item: notificationWidget.visible && notificationWidget.opacity > 0.05 ? notificationWidget : null
        }
        Region {
          item: mediaWidget.visible && mediaWidget.opacity > 0.05 ? mediaWidget : null
        }
      }

      SettingsWidget {
        id: settingsWidget
        winW: widgetsWindow.width
        winH: widgetsWindow.height
        swapHidden: WidgetsService.positionSwapping
        y: widgetsWindow.atTop ? Math.round(widgetsWindow.height - height - widgetsWindow.cornerOffset) : Math.round(widgetsWindow.cornerOffset)
        anchors {
          left: parent.left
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

      CalendarWidget {
        id: calendarWidget
        winW: widgetsWindow.width
        winH: widgetsWindow.height
        swapHidden: WidgetsService.positionSwapping
        y: widgetsWindow.atTop ? widgetsWindow.verticalMargin : (widgetsWindow.height - height - widgetsWindow.verticalMargin)
        anchors {
          left: parent.left
          leftMargin: widgetsWindow.clockLeftMargin
        }
      }

      ActiveWindowWidget {
        id: activeWindowWidget
        winW: widgetsWindow.width
        winH: widgetsWindow.height
        anchors {
          bottom: parent.bottom
          horizontalCenter: parent.horizontalCenter
        }
      }

      MediaWidget {
        id: mediaWidget
        winW: widgetsWindow.width
        winH: widgetsWindow.height
        swapHidden: WidgetsService.positionSwapping
        y: widgetsWindow.atTop ? Math.round(widgetsWindow.height - height - widgetsWindow.mediaCornerOffset) : Math.round(widgetsWindow.mediaCornerOffset)
        anchors {
          horizontalCenter: parent.horizontalCenter
        }
      }

      PrivacyWidget {
        id: privacyWidget
        winW: widgetsWindow.width
        winH: widgetsWindow.height
        swapHidden: WidgetsService.positionSwapping
        y: widgetsWindow.atTop ? widgetsWindow.verticalMargin : (widgetsWindow.height - height - widgetsWindow.verticalMargin)
        anchors {
          right: parent.right
          rightMargin: widgetsWindow.privacyRightMargin
        }
      }

      TrayWidget {
        id: trayWidget
        winW: widgetsWindow.width
        winH: widgetsWindow.height
        swapHidden: WidgetsService.positionSwapping
        y: widgetsWindow.atTop ? widgetsWindow.verticalMargin : (widgetsWindow.height - height - widgetsWindow.verticalMargin)
        anchors {
          right: parent.right
          rightMargin: widgetsWindow.trayRightMargin
        }
      }

      BatteryWidget {
        id: batteryWidget
        winW: widgetsWindow.width
        winH: widgetsWindow.height
        swapHidden: WidgetsService.positionSwapping
        y: widgetsWindow.atTop ? widgetsWindow.verticalMargin : (widgetsWindow.height - height - widgetsWindow.verticalMargin)
        anchors {
          right: parent.right
          rightMargin: widgetsWindow.batteryRightMargin
        }
      }

      QuickSettingsWidget {
        id: quickSettingsWidget
        winW: widgetsWindow.width
        winH: widgetsWindow.height
        swapHidden: WidgetsService.positionSwapping
        y: widgetsWindow.atTop ? widgetsWindow.verticalMargin : (widgetsWindow.height - height - widgetsWindow.verticalMargin)
        anchors {
          right: parent.right
          rightMargin: widgetsWindow.verticalMargin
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

      NotificationWidget {
        id: notificationWidget
        winW: widgetsWindow.width
        winH: widgetsWindow.height
        swapHidden: WidgetsService.positionSwapping
        y: widgetsWindow.atTop ? Math.round(widgetsWindow.height - height - widgetsWindow.cornerOffset) : Math.round(widgetsWindow.cornerOffset)
        anchors {
          right: parent.right
          rightMargin: widgetsWindow.cornerOffset
        }
      }
    }
  }
}
