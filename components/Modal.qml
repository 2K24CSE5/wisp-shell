pragma ComponentBehavior: Bound
import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.configs
import qs.components
import qs.services

Scope {
  id: root

  property bool open: false
  property string namespace: "wisp-modal"
  property bool closeOnBackdropClick: true
  property bool closeOnEscape: true
  property bool canGoBack: false
  property bool needsKeyboard: false
  property bool anchoredToRect: false
  property rect anchorRect: Qt.rect(0, 0, 0, 0)
  property bool anchorAbove: false
  property string anchorSide: "vertical"
  property real anchorMargin: 0

  property var cardWidthFor: (w, h) => 520
  property var cardHeightFor: (w, h) => 0

  property bool popupOpen: false
  property Component popupComponent: null
  property real popupMarginScale: 2.0

  default property Component contentComponent

  signal dismissed
  signal popupDismissed
  signal backRequested
  signal openedOnPrimary(var item)

  readonly property bool useAnchor: root.anchoredToRect
  readonly property bool isActive: open && ModalService.activeModal === root
  readonly property bool wantsKeyboard: root.needsKeyboard || root.closeOnEscape
  readonly property bool presented: isActive || cardOpacity > 0

  property real cardOpacity: 0
  property real cardScale: 0.95

  Component.onCompleted: ModalService.register(root)
  Component.onDestruction: ModalService.unregister(root)

  onOpenChanged: {
    if (open)
      ModalService.claim(root);
    else
      ModalService.release(root);
  }

  Connections {
    target: NiriService
    function onOverviewOpenChanged() {
      if (root.open)
        root.dismissed();
    }
  }

  onPresentedChanged: ModalService.restartFocusGuard()

  onIsActiveChanged: {
    if (Config.blurEnabled) {
      enterAnim.stop();
      exitAnim.stop();
      cardScale = 1;
      cardOpacity = isActive ? 1 : 0;
      return;
    }
    if (isActive) {
      exitAnim.stop();
      enterAnim.restart();
    } else {
      enterAnim.stop();
      exitAnim.restart();
    }
  }

  property Animation enterAnim: SequentialAnimation {
    PauseAnimation {
      duration: ModalService.enterDelay
    }
    ParallelAnimation {
      SpatialAnimation {
        target: root
        property: "cardScale"
        to: 1
        duration: Motion.durationMedium
}
      EffectAnimation {
        target: root
        property: "cardOpacity"
        to: 1
}
    }
  }

  property Animation exitAnim: ParallelAnimation {
    NumberAnimation {
      target: root
      property: "cardScale"
      to: 0.95
      duration: Motion.durationShort
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.standardAccel
    }
    NumberAnimation {
      target: root
      property: "cardOpacity"
      to: 0
      duration: Motion.durationShort
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.standardAccel
    }
  }

  Variants {
    model: Quickshell.screens

    // qmllint disable uncreatable-type
    Scope {
      id: perScreen
      required property var modelData

      PanelWindow {
        id: scrimWindow
        screen: perScreen.modelData
        color: "transparent"
        visible: root.presented
        exclusionMode: ExclusionMode.Ignore
        mask: root.isActive ? scrimRegion : noScrimInput

        Region {
          id: noScrimInput
        }

        Region {
          id: scrimRegion
          item: scrimMouseArea

          Region {
            intersection: Intersection.Subtract
            x: window.cardScreenX
            y: window.cardScreenY
            width: window.isPrimaryScreen ? window.cardW : 0
            height: window.isPrimaryScreen ? window.cardH : 0
          }
        }

        anchors {
          top: true
          bottom: true
          left: true
          right: true
        }

        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        WlrLayershell.namespace: root.namespace + "-scrim"

        MouseArea {
          id: scrimMouseArea
          anchors.fill: parent
          enabled: root.isActive
          onPressed: {
            if (root.closeOnBackdropClick)
              ModalService.dismissActive();
          }
        }
      }

      PanelWindow {
        id: window
        readonly property var modelData: perScreen.modelData
        screen: modelData
        color: "transparent"

        readonly property bool isPrimaryScreen: NiriService.isFocusedScreen(modelData)
        readonly property real screenW: (modelData && modelData.width > 0) ? modelData.width : 1440
        readonly property real screenH: (modelData && modelData.height > 0) ? modelData.height : 900
        readonly property int outerPad: UserInterface.space(screenW, screenH, "layout")
        readonly property int maxW: Math.max(260, screenW - outerPad * 2)
        readonly property int maxH: Math.max(200, screenH - outerPad * 2)
        readonly property real inset: UserInterface.overviewInset(screenW, screenH, "target")
        readonly property real gap: UserInterface.space(screenW, screenH, "gutter")
        readonly property real edgePad: inset + gap
        readonly property real anchorPad: root.anchorMargin > 0 ? root.anchorMargin : (inset + gap)

        property real contentImplicitHeight: 0
        readonly property real wantW: root.cardWidthFor(screenW, screenH)
        readonly property real wantH: root.cardHeightFor(screenW, screenH)
        readonly property int cardW: Math.round(Math.min(maxW, wantW))
        readonly property int cardH: Math.round(Math.min(maxH, wantH > 0 ? wantH : Math.max(80, contentImplicitHeight)))

        readonly property real targetX: {
          if (!root.useAnchor || root.anchorSide === "left")
            return 0;
          const centered = root.anchorRect.x + (root.anchorRect.width - cardW) / 2;
          return Math.max(edgePad, Math.min(screenW - cardW - edgePad, centered));
        }

        readonly property real targetY: {
          if (!root.useAnchor || root.anchorSide !== "left")
            return 0;
          const centeredY = root.anchorRect.y + (root.anchorRect.height - cardH) / 2;
          return Math.max(edgePad, Math.min(screenH - cardH - edgePad, centeredY));
        }

        readonly property int cardScreenX: {
          if (!root.useAnchor)
            return Math.round((screenW - cardW) / 2);
          if (root.anchorSide === "left")
            return Math.round(screenW - anchorPad - cardW);
          return Math.round(targetX);
        }

        readonly property int cardScreenY: {
          if (!root.useAnchor)
            return Math.round((screenH - cardH) / 2);
          if (root.anchorSide === "left")
            return Math.round(targetY);
          if (root.anchorAbove)
            return Math.round(screenH - anchorPad - cardH);
          return Math.round(anchorPad);
        }

        visible: root.presented && isPrimaryScreen
        exclusionMode: ExclusionMode.Ignore
        implicitWidth: cardW
        implicitHeight: cardH

        anchors {
          left: root.useAnchor && root.anchorSide !== "left"
          right: root.useAnchor && root.anchorSide === "left"
          top: root.useAnchor && (root.anchorSide === "left" || !root.anchorAbove)
          bottom: root.useAnchor && root.anchorSide !== "left" && root.anchorAbove
        }

        margins {
          left: (root.useAnchor && root.anchorSide !== "left") ? Math.round(targetX) : 0
          right: (root.useAnchor && root.anchorSide === "left") ? Math.round(anchorPad) : 0
          top: !root.useAnchor ? 0 : (root.anchorSide === "left" ? Math.round(targetY) : (root.anchorAbove ? 0 : Math.round(anchorPad)))
          bottom: (root.useAnchor && root.anchorSide !== "left" && root.anchorAbove) ? Math.round(anchorPad) : 0
        }

        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.keyboardFocus: (root.isActive && isPrimaryScreen && root.wantsKeyboard && !WidgetsService.pointerOverWidget) ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
        WlrLayershell.namespace: root.namespace

        function focusContent() {
          if (!root.isActive || !isPrimaryScreen || !contentLoader.item)
            return;
          if (root.wantsKeyboard)
            card.forceActiveFocus();
          root.openedOnPrimary(contentLoader.item);
        }

        Connections {
          target: root
          function onIsActiveChanged() {
            Qt.callLater(window.focusContent);
          }
        }

        Rectangle {
          id: card
          visible: window.isPrimaryScreen
          focus: window.isPrimaryScreen && root.wantsKeyboard
          anchors.fill: parent

          radius: UserInterface.baseRadius
          color: Theme.backdrop
          clip: true
          transformOrigin: Item.Center
          scale: Config.blurEnabled ? 1.0 : root.cardScale
          opacity: Config.blurEnabled ? 1.0 : root.cardOpacity
          layer.enabled: !Config.blurEnabled && root.cardOpacity > 0 && root.cardOpacity < 1
          layer.smooth: true

          Keys.onEscapePressed: event => {
            if (root.popupOpen) {
              root.popupDismissed();
              event.accepted = true;
              return;
            }
            if (root.canGoBack) {
              root.backRequested();
              event.accepted = true;
              return;
            }
            if (root.closeOnEscape) {
              ModalService.dismissActive();
              event.accepted = true;
            }
          }

          MouseArea {
            anchors.fill: parent
            onClicked: {
              if (root.wantsKeyboard)
                card.forceActiveFocus();
            }
          }

          Binding {
            target: window
            property: "contentImplicitHeight"
            value: contentLoader.implicitHeight
            when: contentLoader.item !== null
            restoreMode: Binding.RestoreNone
          }

          Loader {
            id: contentLoader
            anchors.fill: parent
            active: window.isPrimaryScreen && root.presented
            sourceComponent: root.contentComponent

            onLoaded: {
              if (!item) {
                window.contentImplicitHeight = 0;
                return;
              }
              window.contentImplicitHeight = item.implicitHeight;
              if (typeof item.winW !== "undefined")
                item.winW = Qt.binding(() => window.screenW);
              if (typeof item.winH !== "undefined")
                item.winH = Qt.binding(() => window.screenH);
              Qt.callLater(window.focusContent);
            }
          }

          Rectangle {
            id: popupBackdrop
            anchors.fill: parent
            z: 9
            radius: UserInterface.baseRadius
            color: Theme.background
            visible: opacity > 0
            opacity: root.popupOpen ? 0.65 : 0.0

            Behavior on opacity {
              EffectAnimation {}
            }

            MouseArea {
              anchors.fill: parent
              hoverEnabled: true
              onClicked: root.popupDismissed()
            }
          }

          Rectangle {
            id: popupCard
            anchors {
              fill: parent
              margins: window.outerPad * root.popupMarginScale
            }
            z: 10
            radius: UserInterface.baseRadius
            color: Theme.backdrop
            clip: true
            visible: opacity > 0
            opacity: root.popupOpen ? 1.0 : 0.0
            scale: root.popupOpen ? 1.0 : 0.96

            Behavior on opacity {
              EffectAnimation {}
            }

            Behavior on scale {
              SpatialAnimation {}
            }

            MouseArea {
              anchors.fill: parent
              hoverEnabled: true
              onPressed: mouse => mouse.accepted = true
              onClicked: mouse => mouse.accepted = true
            }

            Loader {
              id: popupLoader
              anchors.fill: parent
              active: window.isPrimaryScreen && root.presented && popupCard.visible && root.popupComponent !== null
              sourceComponent: root.popupComponent

              onLoaded: {
                if (!item)
                  return;
                if (typeof item.winW !== "undefined")
                  item.winW = Qt.binding(() => window.screenW);
                if (typeof item.winH !== "undefined")
                  item.winH = Qt.binding(() => window.screenH);
              }
            }
          }
        }
      }
    }
  }
}
