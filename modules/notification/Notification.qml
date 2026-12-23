pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.configs
import qs.services
import qs.components

Scope {
  id: root

  Modal {
    id: centerModal
    open: NotificationService.centerOpen
    namespace: "wisp-notification-center"
    cardWidthFor: (w, h) => UserInterface.notificationWidth(w, h)
    cardHeightFor: (w, h) => UserInterface.notificationHeight(w, h)
    onDismissed: NotificationService.closeCenter()

    contentComponent: NotificationCenter {}
  }

  Variants {
    model: Quickshell.screens

    // qmllint disable uncreatable-type
    PanelWindow {
      id: toastWindow
      required property var modelData
      screen: modelData

      readonly property real screenW: (screen && screen.width > 0) ? screen.width : 1440
      readonly property real screenH: (screen && screen.height > 0) ? screen.height : 900

      readonly property int layoutPad: UserInterface.space(screenW, screenH, "layout")
      readonly property int sectionPad: UserInterface.space(screenW, screenH, "section")
      readonly property int gutterPad: UserInterface.space(screenW, screenH, "gutter")

      readonly property bool dockedTopBar: WidgetsService.alwaysShowWidgets && WidgetsService.barAtTop
      readonly property int barIconPx: UserInterface.size(screenW, screenH, "bodyLarge")
      readonly property int barSectionSpace: UserInterface.space(screenW, screenH, "section")
      readonly property int dockedBarHeight: barIconPx + (barSectionSpace * 4)

      readonly property real topOffset: dockedTopBar ? (dockedBarHeight + sectionPad) : sectionPad
      readonly property real cardMarginRight: sectionPad
      readonly property real bodyWidth: Math.min(screenW - cardMarginRight * 2, Math.max(320, Math.round(screenW * 0.29)))
      readonly property real liveHeight: Math.min(screenH * 0.68, Math.max(80, toastView.implicitHeight + sectionPad * 2))

      property real cachedHeight: Math.round(screenH * 0.14)

      onLiveHeightChanged: {
        if (NotificationService.hasPopups)
          cachedHeight = liveHeight;
      }

      visible: NotificationService.hasPopups || popupCard.opacity > 0.01
      color: "transparent"
      exclusionMode: ExclusionMode.Ignore

      WlrLayershell.layer: WlrLayer.Overlay
      WlrLayershell.namespace: "wisp-notifications"
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

      anchors {
        top: true
        right: true
      }

      margins {
        top: topOffset
        right: cardMarginRight
      }

      implicitWidth: bodyWidth
      implicitHeight: cachedHeight

      ClippingRectangle {
        id: popupCard
        anchors.top: parent.top
        anchors.right: parent.right
        width: toastWindow.bodyWidth
        height: NotificationService.hasPopups ? toastWindow.cachedHeight : UserInterface.size(toastWindow.screenW, toastWindow.screenH, "displaySmall")
        radius: UserInterface.baseRadius
        color: "transparent"

        Flickable {
          anchors.fill: parent
          contentWidth: width
          contentHeight: toastView.implicitHeight
          interactive: contentHeight > height
          clip: true

          NotificationToast {
            id: toastView
            width: parent.width
            winW: toastWindow.screenW
            winH: toastWindow.screenH
          }
        }
      }
    }
  }
}
