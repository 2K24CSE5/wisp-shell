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
  property bool exclusive: true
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
  readonly property bool isActive: open && (!root.exclusive || ModalService.activeModal === root)
  readonly property bool wantsKeyboard: root.needsKeyboard || root.closeOnEscape
  readonly property bool presented: isActive || cardOpacity > 0

  property real cardOpacity: 0
  property real cardScale: 0.95

  Component.onCompleted: ModalService.register(root)
  Component.onDestruction: ModalService.unregister(root)

  onOpenChanged: {
    ModalService.syncNonExclusive();
    if (!root.exclusive)
      return;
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
        screen: perScreen.modelData
        color: "transparent"
        visible: root.isActive
        exclusionMode: ExclusionMode.Ignore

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
          anchors.fill: parent
          onPressed: {
            if (root.closeOnBackdropClick) {
              if (!root.exclusive)
                root.dismissed();
              else if (ModalService.nonExclusiveOpen)
                ModalService.dismissNonExclusive();
              else
                ModalService.dismissActive();
            }
          }
        }
      }

      PanelWindow {
        id: window
        readonly property var modelData: perScreen.modelData
        screen: modelData
        color: "transparent"

        readonly property bool isPrimaryScreen: NiriService.isFocusedScreen(modelData)
        readonly property int outerPad: UserInterface.space(width, height, "layout")
        readonly property int maxW: Math.max(260, width - outerPad * 2)
        readonly property int maxH: Math.max(200, height - outerPad * 2)

        visible: root.presented
        exclusionMode: ExclusionMode.Ignore
        mask: (root.isActive && isPrimaryScreen) ? cardRegion : noInput

        Region {
          id: noInput
        }

        Region {
          id: cardRegion
          item: card
        }

        anchors {
          top: true
          bottom: true
          left: true
          right: true
        }

        WlrLayershell.layer: WlrLayer.Overlay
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

        Connections {
          target: ModalService
          function onRefocusActiveModal() {
            if (root.isActive && window.isPrimaryScreen)
              Qt.callLater(window.focusContent);
          }
        }

        Rectangle {
          id: card
          visible: window.isPrimaryScreen
          focus: window.isPrimaryScreen && root.wantsKeyboard
          anchors.centerIn: root.useAnchor ? undefined : parent

          property real contentImplicitHeight: 0
          readonly property real wantW: root.cardWidthFor(window.width, window.height)
          readonly property real wantH: root.cardHeightFor(window.width, window.height)

          width: Math.min(window.maxW, wantW)
          height: Math.min(window.maxH, wantH > 0 ? wantH : Math.max(80, contentImplicitHeight))

          readonly property real inset: UserInterface.overviewInset(window.width, window.height, "target")
          readonly property real gap: UserInterface.space(window.width, window.height, "gutter")
          readonly property real edgePad: inset + gap
          readonly property real anchorPad: root.anchorMargin > 0 ? root.anchorMargin : (inset + gap)

          x: {
            if (!root.useAnchor)
              return x;
            if (root.anchorSide === "left")
              return Math.max(edgePad, window.width - anchorPad - width);
            const centered = root.anchorRect.x + (root.anchorRect.width - width) / 2;
            return Math.max(edgePad, Math.min(window.width - width - edgePad, centered));
          }

          y: {
            if (!root.useAnchor)
              return y;
            if (root.anchorSide === "left") {
              const centeredY = root.anchorRect.y + (root.anchorRect.height - height) / 2;
              return Math.max(edgePad, Math.min(window.height - height - edgePad, centeredY));
            }
            if (root.anchorAbove)
              return Math.max(inset + gap, window.height - anchorPad - height);
            return Math.min(window.height - height - (inset + gap), anchorPad);
          }

          Behavior on x {
            enabled: root.cardOpacity >= 0.99 && root.useAnchor
            EffectAnimation {
              duration: Motion.durationWallpaper
}
          }

          Behavior on y {
            enabled: root.cardOpacity >= 0.99 && root.useAnchor
            EffectAnimation {
              duration: Motion.durationWallpaper
}
          }

          radius: UserInterface.baseRadius
          color: Theme.background
          clip: true
          transformOrigin: Item.Center
          scale: root.cardScale
          opacity: root.cardOpacity
          layer.enabled: root.cardOpacity > 0 && root.cardOpacity < 1
          layer.smooth: true

          Keys.onEscapePressed: event => {
            if (root.exclusive && ModalService.nonExclusiveOpen) {
              ModalService.dismissNonExclusive();
              event.accepted = true;
              return;
            }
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
              if (!root.exclusive)
                root.dismissed();
              else
                ModalService.dismissActive();
              event.accepted = true;
            }
          }

          MouseArea {
            anchors.fill: parent
            z: 1000
            enabled: root.exclusive && ModalService.nonExclusiveOpen
            acceptedButtons: Qt.AllButtons
            hoverEnabled: true
            onPressed: mouse => {
              ModalService.dismissNonExclusive();
              mouse.accepted = true;
            }
            onWheel: wheel => wheel.accepted = true
          }

          MouseArea {
            anchors.fill: parent
            onClicked: {
              if (root.wantsKeyboard)
                card.forceActiveFocus();
            }
          }

          Binding {
            target: card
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
                card.contentImplicitHeight = 0;
                return;
              }
              card.contentImplicitHeight = item.implicitHeight;
              if (typeof item.winW !== "undefined")
                item.winW = Qt.binding(() => window.width);
              if (typeof item.winH !== "undefined")
                item.winH = Qt.binding(() => window.height);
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
            color: Theme.background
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
                  item.winW = Qt.binding(() => window.width);
                if (typeof item.winH !== "undefined")
                  item.winH = Qt.binding(() => window.height);
              }
            }
          }
        }
      }
    }
  }
}
