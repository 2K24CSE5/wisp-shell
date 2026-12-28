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
    canGoBack: NotificationService.viewingHistory
    needsKeyboard: true
    namespace: "wisp-notification-center"
    anchoredToRect: NotificationService.anchorRect.width > 0
    anchorRect: NotificationService.anchorRect
    anchorAbove: WidgetsService.widgetsAtTop
    cardWidthFor: (w, h) => UserInterface.size(w, h, "notificationCenterWidth")
    cardHeightFor: (w, h) => UserInterface.size(w, h, "notificationCenterHeight")
    onDismissed: NotificationService.closeCenter()
    onBackRequested: NotificationService.viewingHistory = false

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
      readonly property real maxInset: UserInterface.overviewInset(screenW, screenH, "target")
      property real inset: UserInterface.overviewInset(screenW, screenH, "inset")

      Behavior on inset {
        EffectAnimation {
          duration: Motion.durationWallpaper
        }
      }

      readonly property bool anchorTop: Config.toastPosition.startsWith("top")
      readonly property bool anchorRight: Config.toastPosition.endsWith("right")
      readonly property real maxToastHeight: Math.round(screenH * 0.68)
      readonly property real topOffset: inset + sectionPad
      readonly property real bottomOffset: inset + sectionPad
      readonly property real cardMarginSide: inset + sectionPad
      readonly property real bodyWidth: Math.min(screenW - sectionPad * 2, UserInterface.size(screenW, screenH, "notificationToastWidth"))

      readonly property bool isFocusedScreen: NiriService.isFocusedScreen(screen)
      visible: isFocusedScreen && (NotificationService.hasPopups || toastView.implicitHeight > 0)
      color: "transparent"
      exclusionMode: ExclusionMode.Ignore

      mask: NotificationService.hasPopups ? toastRegion : emptyRegion

      Region {
        id: emptyRegion
      }

      Region {
        id: toastRegion
        item: toastView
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

      implicitWidth: bodyWidth + maxInset + sectionPad
      implicitHeight: maxToastHeight + maxInset + sectionPad

      ClippingRectangle {
        id: popupCard
        anchors.top: toastWindow.anchorTop ? parent.top : undefined
        anchors.topMargin: toastWindow.anchorTop ? toastWindow.topOffset : 0
        anchors.bottom: !toastWindow.anchorTop ? parent.bottom : undefined
        anchors.bottomMargin: !toastWindow.anchorTop ? toastWindow.bottomOffset : 0
        anchors.left: !toastWindow.anchorRight ? parent.left : undefined
        anchors.leftMargin: !toastWindow.anchorRight ? toastWindow.cardMarginSide : 0
        anchors.right: toastWindow.anchorRight ? parent.right : undefined
        anchors.rightMargin: toastWindow.anchorRight ? toastWindow.cardMarginSide : 0
        width: toastWindow.bodyWidth
        height: Math.min(toastWindow.maxToastHeight, Math.max(0, toastView.implicitHeight))
        radius: UserInterface.baseRadius
        color: "transparent"

        Flickable {
          anchors.fill: parent
          contentWidth: width
          contentHeight: toastView.implicitHeight

          SmoothScroll {}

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
