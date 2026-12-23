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

      visible: WidgetsService.overviewOpen || WidgetsService.alwaysShowWidgets || WidgetsService.barHiding || barRevealAnim.running || barRevealProgress > 0.001 || settingsWidget.visible || notificationWidget.visible || workspaceWidget.visible || activeWindowWidget.visible || quickSettingsWidget.visible || batteryWidget.visible || trayWidget.visible || dateTimeWidget.visible || launcherWidget.visible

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

      readonly property bool effectiveWidgetsAtTop: WidgetsService.barAtTop
      readonly property bool useBarLayout: WidgetsService.useBarLayout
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

      readonly property int topLeftOffset: UserInterface.overviewInset(widgetsWindow.width, widgetsWindow.height, "margin", settingsWidget.size)
      readonly property int bottomRightOffset: UserInterface.overviewInset(widgetsWindow.width, widgetsWindow.height, "margin", quickSettingsWidget.widgetHeight)
      readonly property int widgetGap: UserInterface.space(widgetsWindow.width, widgetsWindow.height, "section") + batteryWidget.surfaceInset + quickSettingsWidget.surfaceInset

      property real cornerOffset: topLeftOffset
      property real quickCornerOffset: bottomRightOffset

      readonly property real frameInset: UserInterface.overviewInset(widgetsWindow.width, widgetsWindow.height, "target", 0)

      function frameMargin(widgetSize) {
        return Math.max(0, Math.round((frameInset - widgetSize) / 2));
      }

      readonly property int barVerticalMargin: frameMargin(quickSettingsWidget.widgetHeight)
      readonly property int barLeftMargin: frameMargin(settingsWidget.size)

      readonly property int clockVerticalMargin: useBarLayout ? barVerticalMargin : Math.round(quickCornerOffset)
      readonly property int clockLeftMargin: useBarLayout ? barLeftMargin : Math.round(cornerOffset)
      readonly property int sideWidgetsVerticalMargin: useBarLayout ? barVerticalMargin : Math.round(quickCornerOffset)
      readonly property int quickRightMargin: useBarLayout ? barVerticalMargin : Math.round(quickCornerOffset)
      readonly property int batteryRightMargin: Math.round((useBarLayout ? barVerticalMargin : quickCornerOffset) + quickSettingsWidget.widgetWidth + widgetGap)
      readonly property int trayRightMargin: Math.round(batteryRightMargin + batteryWidget.widgetWidth + widgetGap)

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
          item: dateTimeWidget.visible && dateTimeWidget.opacity > 0.05 ? dateTimeWidget : null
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
          topMargin: widgetsWindow.effectiveWidgetsAtTop ? 0 : widgetsWindow.cornerOffset
          bottomMargin: widgetsWindow.effectiveWidgetsAtTop ? widgetsWindow.cornerOffset : 0
        }

        states: [
          State {
            name: "bottom"
            when: widgetsWindow.effectiveWidgetsAtTop
            AnchorChanges {
              target: settingsWidget
              anchors.bottom: settingsWidget.parent.bottom
              anchors.top: undefined
            }
          },
          State {
            name: "top"
            when: !widgetsWindow.effectiveWidgetsAtTop
            AnchorChanges {
              target: settingsWidget
              anchors.top: settingsWidget.parent.top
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

      DateTimeWidget {
        id: dateTimeWidget
        winW: widgetsWindow.width
        winH: widgetsWindow.height
        forceShow: widgetsWindow.useBarLayout
        swapHidden: WidgetsService.positionSwapping
        barRevealProgress: widgetsWindow.barRevealProgress
        backdropColor: WidgetsService.barBackdropColor
        anchors {
          left: parent.left
          leftMargin: widgetsWindow.clockLeftMargin
          topMargin: widgetsWindow.effectiveWidgetsAtTop ? widgetsWindow.clockVerticalMargin : 0
          bottomMargin: widgetsWindow.effectiveWidgetsAtTop ? 0 : widgetsWindow.clockVerticalMargin
        }

        states: [
          State {
            name: "top"
            when: widgetsWindow.effectiveWidgetsAtTop
            AnchorChanges {
              target: dateTimeWidget
              anchors.top: dateTimeWidget.parent.top
              anchors.bottom: undefined
            }
          },
          State {
            name: "bottom"
            when: !widgetsWindow.effectiveWidgetsAtTop
            AnchorChanges {
              target: dateTimeWidget
              anchors.bottom: dateTimeWidget.parent.bottom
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
          bottomMargin: 0
        }
      }

      TrayWidget {
        id: trayWidget
        winW: widgetsWindow.width
        winH: widgetsWindow.height
        forceShow: widgetsWindow.useBarLayout
        swapHidden: WidgetsService.positionSwapping
        barRevealProgress: widgetsWindow.barRevealProgress
        backdropColor: WidgetsService.barBackdropColor
        anchors {
          right: parent.right
          rightMargin: widgetsWindow.trayRightMargin
          topMargin: widgetsWindow.effectiveWidgetsAtTop ? widgetsWindow.sideWidgetsVerticalMargin : 0
          bottomMargin: widgetsWindow.effectiveWidgetsAtTop ? 0 : widgetsWindow.sideWidgetsVerticalMargin
        }

        states: [
          State {
            name: "top"
            when: widgetsWindow.effectiveWidgetsAtTop
            AnchorChanges {
              target: trayWidget
              anchors.top: trayWidget.parent.top
              anchors.bottom: undefined
            }
          },
          State {
            name: "bottom"
            when: !widgetsWindow.effectiveWidgetsAtTop
            AnchorChanges {
              target: trayWidget
              anchors.bottom: trayWidget.parent.bottom
              anchors.top: undefined
            }
          }
        ]
      }

      BatteryWidget {
        id: batteryWidget
        winW: widgetsWindow.width
        winH: widgetsWindow.height
        forceShow: widgetsWindow.useBarLayout
        swapHidden: WidgetsService.positionSwapping
        barRevealProgress: widgetsWindow.barRevealProgress
        backdropColor: WidgetsService.barBackdropColor
        anchors {
          right: parent.right
          rightMargin: widgetsWindow.batteryRightMargin
          topMargin: widgetsWindow.effectiveWidgetsAtTop ? widgetsWindow.sideWidgetsVerticalMargin : 0
          bottomMargin: widgetsWindow.effectiveWidgetsAtTop ? 0 : widgetsWindow.sideWidgetsVerticalMargin
        }

        states: [
          State {
            name: "top"
            when: widgetsWindow.effectiveWidgetsAtTop
            AnchorChanges {
              target: batteryWidget
              anchors.top: batteryWidget.parent.top
              anchors.bottom: undefined
            }
          },
          State {
            name: "bottom"
            when: !widgetsWindow.effectiveWidgetsAtTop
            AnchorChanges {
              target: batteryWidget
              anchors.bottom: batteryWidget.parent.bottom
              anchors.top: undefined
            }
          }
        ]
      }

      QuickSettingsWidget {
        id: quickSettingsWidget
        winW: widgetsWindow.width
        winH: widgetsWindow.height
        forceShow: widgetsWindow.useBarLayout
        swapHidden: WidgetsService.positionSwapping
        barRevealProgress: widgetsWindow.barRevealProgress
        backdropColor: WidgetsService.barBackdropColor
        anchors {
          right: parent.right
          rightMargin: widgetsWindow.quickRightMargin
          topMargin: widgetsWindow.effectiveWidgetsAtTop ? widgetsWindow.sideWidgetsVerticalMargin : 0
          bottomMargin: widgetsWindow.effectiveWidgetsAtTop ? 0 : widgetsWindow.sideWidgetsVerticalMargin
        }

        states: [
          State {
            name: "top"
            when: widgetsWindow.effectiveWidgetsAtTop
            AnchorChanges {
              target: quickSettingsWidget
              anchors.top: quickSettingsWidget.parent.top
              anchors.bottom: undefined
            }
          },
          State {
            name: "bottom"
            when: !widgetsWindow.effectiveWidgetsAtTop
            AnchorChanges {
              target: quickSettingsWidget
              anchors.bottom: quickSettingsWidget.parent.bottom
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
          topMargin: widgetsWindow.effectiveWidgetsAtTop ? 0 : widgetsWindow.cornerOffset
          bottomMargin: widgetsWindow.effectiveWidgetsAtTop ? widgetsWindow.cornerOffset : 0
        }

        states: [
          State {
            name: "bottom"
            when: widgetsWindow.effectiveWidgetsAtTop
            AnchorChanges {
              target: notificationWidget
              anchors.bottom: notificationWidget.parent.bottom
              anchors.top: undefined
            }
          },
          State {
            name: "top"
            when: !widgetsWindow.effectiveWidgetsAtTop
            AnchorChanges {
              target: notificationWidget
              anchors.top: notificationWidget.parent.top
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

      readonly property int barIconPx: UserInterface.size(bottomBarWindow.width, bottomBarWindow.height, "bodyLarge")
      readonly property int barSectionSpace: UserInterface.space(bottomBarWindow.width, bottomBarWindow.height, "section")
      readonly property int barHeight: barIconPx + (barSectionSpace * 4)

      visible: WidgetsService.zoneActive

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

      implicitHeight: barHeight
      color: "transparent"
    }
  }
}
