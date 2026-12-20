pragma ComponentBehavior: Bound
import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.configs
import qs.services

Scope {
  id: root

  readonly property bool alwaysShowBottom: Boolean(Config.alwaysShowWidgets)
  readonly property bool anyOverviewWidgetActive: Boolean(NiriService.overviewOpen)
  readonly property bool barModeActive: root.alwaysShowBottom && !root.anyOverviewWidgetActive

  Variants {
    model: Quickshell.screens

    // qmllint disable uncreatable-type
    PanelWindow {
      id: widgetsWindow
      required property var modelData
      screen: modelData

      visible: root.anyOverviewWidgetActive || root.alwaysShowBottom || settingsWidget.visible || workspaceWidget.visible || activeWindowWidget.visible || quickSettingsWidget.visible || batteryWidget.visible || dateTimeWidget.visible || launcherWidget.visible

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

      readonly property real frameInset: UserInterface.overviewInset(widgetsWindow.width, widgetsWindow.height, "target", 0)

      function frameMargin(widgetSize) {
        return Math.max(0, Math.round((frameInset - widgetSize) / 2));
      }

      readonly property int barBottomMargin: frameMargin(quickSettingsWidget.widgetHeight)
      readonly property int barLeftMargin: frameMargin(settingsWidget.size)

      readonly property int clockBottomMargin: root.alwaysShowBottom ? barBottomMargin : Math.round(quickCornerOffset)
      readonly property int clockLeftMargin: root.alwaysShowBottom ? barLeftMargin : Math.round(cornerOffset)
      readonly property int bottomWidgetsBottomMargin: root.alwaysShowBottom ? barBottomMargin : Math.round(quickCornerOffset)
      readonly property int quickRightMargin: root.alwaysShowBottom ? barBottomMargin : Math.round(quickCornerOffset)
      readonly property int batteryRightMargin: Math.round((root.alwaysShowBottom ? barBottomMargin : quickCornerOffset) + quickSettingsWidget.widgetWidth + widgetGap)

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
        forceShow: root.alwaysShowBottom
        backdropColor: root.alwaysShowBottom ? Theme.background : "transparent"
        anchors {
          bottom: parent.bottom
          left: parent.left
          bottomMargin: widgetsWindow.clockBottomMargin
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
          bottomMargin: 0
        }
      }

      BatteryWidget {
        id: batteryWidget
        winW: widgetsWindow.width
        winH: widgetsWindow.height
        forceShow: root.alwaysShowBottom
        backdropColor: root.alwaysShowBottom ? Theme.background : "transparent"
        anchors {
          bottom: parent.bottom
          right: parent.right
          bottomMargin: widgetsWindow.bottomWidgetsBottomMargin
          rightMargin: widgetsWindow.batteryRightMargin
        }
      }

      QuickSettingsWidget {
        id: quickSettingsWidget
        winW: widgetsWindow.width
        winH: widgetsWindow.height
        forceShow: root.alwaysShowBottom
        backdropColor: root.alwaysShowBottom ? Theme.background : "transparent"
        anchors {
          bottom: parent.bottom
          right: parent.right
          bottomMargin: widgetsWindow.bottomWidgetsBottomMargin
          rightMargin: widgetsWindow.quickRightMargin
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

      visible: root.barModeActive

      WlrLayershell.layer: WlrLayer.Top
      WlrLayershell.namespace: "wisp-bottom-bar"
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
      exclusionMode: ExclusionMode.Normal
      exclusiveZone: root.barModeActive ? barHeight : 0

      anchors {
        bottom: true
        left: true
        right: true
      }

      implicitHeight: barHeight
      color: "transparent"
    }
  }
}
