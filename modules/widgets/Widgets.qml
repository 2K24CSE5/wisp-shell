pragma ComponentBehavior: Bound
import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.configs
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

      visible: WidgetsService.overviewOpen || WidgetsService.alwaysShowWidgets || WidgetsService.barHiding || barRevealAnim.running || barRevealProgress > 0.001 || settingsWidget.visible || notificationWidget.visible || workspaceWidget.visible || activeWindowWidget.visible || quickSettingsWidget.visible || batteryWidget.visible || trayWidget.visible || calendarWidget.visible || launcherWidget.visible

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

      readonly property bool atTop: WidgetsService.barAtTop
      readonly property bool barMode: WidgetsService.useBarLayout
      property real barRevealProgress: 0.0

      Component.onCompleted: barRevealProgress = WidgetsService.revealTarget

      Connections {
        target: WidgetsService
        function onRevealTargetChanged() {
          widgetsWindow.barRevealProgress = WidgetsService.revealTarget;
        }
      }

      Behavior on barRevealProgress {
        NumberAnimation {
          id: barRevealAnim
          duration: Motion.durationMedium
          easing.type: Easing.Bezier
          easing.bezierCurve: Motion.expressiveEffects
        }
      }

      property real cornerOffset: WidgetsService.cornerOffsetFor(width, height, settingsWidget.size)
      property real quickCornerOffset: WidgetsService.cornerOffsetFor(width, height, quickSettingsWidget.widgetHeight)

      readonly property int widgetGap: WidgetsService.widgetGapFor(width, height, batteryWidget.surfaceInset, quickSettingsWidget.surfaceInset)
      readonly property int verticalMargin: WidgetsService.verticalMarginFor(width, height, quickSettingsWidget.widgetHeight, quickCornerOffset)
      readonly property int clockLeftMargin: WidgetsService.clockLeftMarginFor(width, height, settingsWidget.size, cornerOffset)
      readonly property int batteryRightMargin: WidgetsService.batteryRightMarginFor(verticalMargin, Config.showQuickSettingsWidget ? quickSettingsWidget.widgetWidth : 0, Config.showQuickSettingsWidget ? widgetGap : 0)
      readonly property int trayRightMargin: WidgetsService.trayRightMarginFor(batteryRightMargin, (Config.showBatteryWidget && batteryWidget.available) ? batteryWidget.widgetWidth : 0, (Config.showBatteryWidget && batteryWidget.available) ? widgetGap : 0)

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
          item: trayWidget.visible && trayWidget.opacity > 0.05 ? trayWidget : null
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
      }

      SettingsWidget {
        id: settingsWidget
        winW: widgetsWindow.width
        winH: widgetsWindow.height
        swapHidden: WidgetsService.positionSwapping
        anchors {
          left: parent.left
          leftMargin: widgetsWindow.cornerOffset
          topMargin: widgetsWindow.atTop ? 0 : widgetsWindow.cornerOffset
          bottomMargin: widgetsWindow.atTop ? widgetsWindow.cornerOffset : 0
        }
        states: [
          State {
            when: widgetsWindow.atTop
            AnchorChanges {
              target: settingsWidget
              anchors.bottom: parent.bottom
              anchors.top: undefined
            }
          },
          State {
            when: !widgetsWindow.atTop
            AnchorChanges {
              target: settingsWidget
              anchors.top: parent.top
              anchors.bottom: undefined
            }
          }
        ]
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
        forceShow: widgetsWindow.barMode
        swapHidden: WidgetsService.positionSwapping
        barRevealProgress: widgetsWindow.barRevealProgress
        backdropColor: WidgetsService.barBackdropColor
        anchors {
          left: parent.left
          leftMargin: widgetsWindow.clockLeftMargin
          topMargin: widgetsWindow.atTop ? widgetsWindow.verticalMargin : 0
          bottomMargin: widgetsWindow.atTop ? 0 : widgetsWindow.verticalMargin
        }
        states: [
          State {
            when: widgetsWindow.atTop
            AnchorChanges {
              target: calendarWidget
              anchors.top: parent.top
              anchors.bottom: undefined
            }
          },
          State {
            when: !widgetsWindow.atTop
            AnchorChanges {
              target: calendarWidget
              anchors.bottom: parent.bottom
              anchors.top: undefined
            }
          }
        ]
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

      TrayWidget {
        id: trayWidget
        winW: widgetsWindow.width
        winH: widgetsWindow.height
        forceShow: widgetsWindow.barMode
        swapHidden: WidgetsService.positionSwapping
        barRevealProgress: widgetsWindow.barRevealProgress
        backdropColor: WidgetsService.barBackdropColor
        anchors {
          right: parent.right
          rightMargin: widgetsWindow.trayRightMargin
          topMargin: widgetsWindow.atTop ? widgetsWindow.verticalMargin : 0
          bottomMargin: widgetsWindow.atTop ? 0 : widgetsWindow.verticalMargin
        }
        states: [
          State {
            when: widgetsWindow.atTop
            AnchorChanges {
              target: trayWidget
              anchors.top: parent.top
              anchors.bottom: undefined
            }
          },
          State {
            when: !widgetsWindow.atTop
            AnchorChanges {
              target: trayWidget
              anchors.bottom: parent.bottom
              anchors.top: undefined
            }
          }
        ]
      }

      BatteryWidget {
        id: batteryWidget
        winW: widgetsWindow.width
        winH: widgetsWindow.height
        forceShow: widgetsWindow.barMode
        swapHidden: WidgetsService.positionSwapping
        barRevealProgress: widgetsWindow.barRevealProgress
        backdropColor: WidgetsService.barBackdropColor
        anchors {
          right: parent.right
          rightMargin: widgetsWindow.batteryRightMargin
          topMargin: widgetsWindow.atTop ? widgetsWindow.verticalMargin : 0
          bottomMargin: widgetsWindow.atTop ? 0 : widgetsWindow.verticalMargin
        }
        states: [
          State {
            when: widgetsWindow.atTop
            AnchorChanges {
              target: batteryWidget
              anchors.top: parent.top
              anchors.bottom: undefined
            }
          },
          State {
            when: !widgetsWindow.atTop
            AnchorChanges {
              target: batteryWidget
              anchors.bottom: parent.bottom
              anchors.top: undefined
            }
          }
        ]
      }

      QuickSettingsWidget {
        id: quickSettingsWidget
        winW: widgetsWindow.width
        winH: widgetsWindow.height
        forceShow: widgetsWindow.barMode
        swapHidden: WidgetsService.positionSwapping
        barRevealProgress: widgetsWindow.barRevealProgress
        backdropColor: WidgetsService.barBackdropColor
        anchors {
          right: parent.right
          rightMargin: widgetsWindow.verticalMargin
          topMargin: widgetsWindow.atTop ? widgetsWindow.verticalMargin : 0
          bottomMargin: widgetsWindow.atTop ? 0 : widgetsWindow.verticalMargin
        }
        states: [
          State {
            when: widgetsWindow.atTop
            AnchorChanges {
              target: quickSettingsWidget
              anchors.top: parent.top
              anchors.bottom: undefined
            }
          },
          State {
            when: !widgetsWindow.atTop
            AnchorChanges {
              target: quickSettingsWidget
              anchors.bottom: parent.bottom
              anchors.top: undefined
            }
          }
        ]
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
        anchors {
          right: parent.right
          rightMargin: widgetsWindow.cornerOffset
          topMargin: widgetsWindow.atTop ? 0 : widgetsWindow.cornerOffset
          bottomMargin: widgetsWindow.atTop ? widgetsWindow.cornerOffset : 0
        }
        states: [
          State {
            when: widgetsWindow.atTop
            AnchorChanges {
              target: notificationWidget
              anchors.bottom: parent.bottom
              anchors.top: undefined
            }
          },
          State {
            when: !widgetsWindow.atTop
            AnchorChanges {
              target: notificationWidget
              anchors.top: parent.top
              anchors.bottom: undefined
            }
          }
        ]
      }
    }
  }

  Variants {
    model: Quickshell.screens

    // qmllint disable uncreatable-type
    PanelWindow {
      id: bottomBarWindow
      required property var modelData
      screen: modelData
      color: "transparent"

      readonly property int barHeight: WidgetsService.barHeightFor(width, height)

      visible: WidgetsService.zoneActive
      implicitHeight: barHeight

      WlrLayershell.layer: WlrLayer.Top
      WlrLayershell.namespace: "wisp-bar"
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
      exclusionMode: ExclusionMode.Normal
      exclusiveZone: WidgetsService.zoneActive ? barHeight : 0

      anchors {
        top: WidgetsService.barAtTop
        bottom: !WidgetsService.barAtTop
        left: true
        right: true
      }
    }
  }
}
