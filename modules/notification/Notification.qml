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
    cardWidthFor: (w, h) => UserInterface.size(w, h, "notificationCenterWidth")
    cardHeightFor: (w, h) => UserInterface.size(w, h, "notificationCenterHeight")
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

      readonly property int sectionPad: UserInterface.space(screenW, screenH, "section")
      readonly property int gutterPad: UserInterface.space(screenW, screenH, "gutter")

      readonly property bool anchorTop: Config.toastPosition.startsWith("top")
      readonly property bool anchorRight: Config.toastPosition.endsWith("right")
      readonly property bool dockedTopBar: WidgetsService.alwaysShowWidgets && WidgetsService.barAtTop
      readonly property bool dockedBottomBar: WidgetsService.alwaysShowWidgets && !WidgetsService.barAtTop
      readonly property int dockedBarHeight: WidgetsService.barHeightFor(screenW, screenH)

      readonly property real topOffset: (dockedTopBar && anchorTop) ? (dockedBarHeight + sectionPad) : sectionPad
      readonly property real bottomOffset: (dockedBottomBar && !anchorTop) ? (dockedBarHeight + sectionPad) : sectionPad
      readonly property real cardMarginSide: sectionPad
      readonly property real bodyWidth: Math.min(screenW - cardMarginSide * 2, Math.max(320, Math.round(screenW * 0.29)))
      readonly property real liveHeight: Math.min(screenH * 0.68, Math.max(80, toastView.implicitHeight + sectionPad * 2))

      property real cachedHeight: Math.round(screenH * 0.14)

      onLiveHeightChanged: {
        if (NotificationService.hasPopups)
          cachedHeight = liveHeight;
      }

      visible: NotificationService.hasPopups || toastView.implicitHeight > 0
      color: "transparent"
      exclusionMode: ExclusionMode.Ignore

      mask: NotificationService.hasPopups ? toastRegion : emptyRegion

      Region {
        id: emptyRegion
      }

      Region {
        id: toastRegion
        item: popupCard
      }

      WlrLayershell.layer: WlrLayer.Overlay
      WlrLayershell.namespace: "wisp-notifications"
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

      anchors {
        top: anchorTop
        bottom: !anchorTop
        left: !anchorRight
        right: anchorRight
      }

      margins {
        top: anchorTop ? topOffset : 0
        bottom: !anchorTop ? bottomOffset : 0
        left: !anchorRight ? cardMarginSide : 0
        right: anchorRight ? cardMarginSide : 0
      }

      implicitWidth: bodyWidth
      implicitHeight: cachedHeight

      ClippingRectangle {
        id: popupCard
        anchors.top: toastWindow.anchorTop ? parent.top : undefined
        anchors.bottom: !toastWindow.anchorTop ? parent.bottom : undefined
        anchors.left: !toastWindow.anchorRight ? parent.left : undefined
        anchors.right: toastWindow.anchorRight ? parent.right : undefined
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
