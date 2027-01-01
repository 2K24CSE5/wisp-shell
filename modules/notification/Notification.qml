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
    anchorAbove: false
    cardWidthFor: (w, h) => UserInterface.size(w, h, "notificationCenterWidth")
    cardHeightFor: (w, h) => UserInterface.size(w, h, "notificationCenterHeight")
    onDismissed: NotificationService.closeCenter()
    onBackRequested: NotificationService.viewingHistory = false

    contentComponent: NotificationCenter {}
  }

  Variants {
    model: Quickshell.screens

    // qmllint disable uncreatable-type
    Scope {
      id: perScreen
      required property var modelData

      readonly property real screenW: (modelData && modelData.width > 0) ? modelData.width : 1440
      readonly property real screenH: (modelData && modelData.height > 0) ? modelData.height : 900
      readonly property int sectionPad: UserInterface.space(screenW, screenH, "section")
      property real inset: UserInterface.overviewInset(screenW, screenH, "inset")

      Behavior on inset {
        EffectAnimation {
          duration: Motion.durationWallpaper
        }
      }

      readonly property real topOffset: inset + sectionPad
      readonly property real cardMarginSide: inset + sectionPad
      readonly property real bodyWidth: Math.min(screenW - sectionPad * 2, UserInterface.size(screenW, screenH, "notificationToastWidth"))
      readonly property bool isFocusedScreen: NiriService.isFocusedScreen(modelData)

      property var groupHeights: ({})

      function setGroupHeight(key, h) {
        if (!key || groupHeights[key] === h)
          return;
        const next = Object.assign({}, groupHeights);
        next[key] = h;
        groupHeights = next;
      }

      function removeGroupHeight(key) {
        if (!key || !(key in groupHeights))
          return;
        const next = Object.assign({}, groupHeights);
        delete next[key];
        groupHeights = next;
      }

      function offsetAbove(idx) {
        const groups = NotificationService.toastGroups;
        let y = 0;
        for (let i = 0; i < idx && i < groups.length; i++) {
          const g = groups[i];
          const key = g ? g.appName : "";
          const h = Number(groupHeights[key]) || 0;
          if (h > 0)
            y += h + sectionPad;
        }
        return y;
      }

      Variants {
        model: perScreen.isFocusedScreen ? NotificationService.toastGroups : []

        PanelWindow {
          id: toastWindow
          required property var modelData
          screen: perScreen.modelData

          readonly property string groupKey: modelData ? String(modelData.appName) : ""
          readonly property int groupIndex: {
            const groups = NotificationService.toastGroups;
            for (let i = 0; i < groups.length; i++) {
              if (groups[i] && groups[i].appName === groupKey)
                return i;
            }
            return 0;
          }
          readonly property int cardH: Math.floor(Math.max(1, toastView.implicitHeight))

          onCardHChanged: perScreen.setGroupHeight(groupKey, cardH)
          Component.onCompleted: perScreen.setGroupHeight(groupKey, cardH)
          Component.onDestruction: perScreen.removeGroupHeight(groupKey)

          visible: !Config.blurEnabled || !NotificationService.isToastGroupDismissing(groupKey, modelData && modelData.notifications ? modelData.notifications : [])
          color: "transparent"
          exclusionMode: ExclusionMode.Ignore

          WlrLayershell.layer: WlrLayer.Overlay
          WlrLayershell.namespace: "wisp-notifications"
          WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

          anchors {
            top: true
            right: true
          }

          property real topMarginAnim: Math.round(perScreen.topOffset + perScreen.offsetAbove(toastWindow.groupIndex))

          Behavior on topMarginAnim {
            enabled: !Config.blurEnabled
            SpatialAnimation {}
          }

          margins {
            top: Math.round(toastWindow.topMarginAnim)
            right: Math.round(perScreen.cardMarginSide)
          }

          implicitWidth: Math.round(perScreen.bodyWidth)
          implicitHeight: cardH

          ClippingRectangle {
            anchors.fill: parent
            radius: UserInterface.baseRadius
            color: Theme.backdrop

            NotificationToast {
              id: toastView
              width: parent.width
              winW: perScreen.screenW
              winH: perScreen.screenH
              singleGroup: toastWindow.modelData
            }
          }
        }
      }
    }
  }
}
