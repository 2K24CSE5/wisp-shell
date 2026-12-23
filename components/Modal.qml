pragma ComponentBehavior: Bound
import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.configs
import qs.services

Scope {
  id: root

  property bool open: false
  property string namespace: "wisp-modal"
  property real scrimOpacity: 0.35
  property bool closeOnBackdropClick: true
  property bool closeOnEscape: true
  property bool anchoredToRect: false
  property rect anchorRect: Qt.rect(0, 0, 0, 0)
  property bool anchorAbove: false
  property real anchorMargin: 0

  property var cardWidthFor: (w, h) => 520
  property var cardHeightFor: (w, h) => 0

  default property Component contentComponent

  signal dismissed
  signal openedOnPrimary(var item)

  readonly property bool isActive: open && ModalService.activeModal === root
  readonly property bool presented: isActive || scrimProgress > 0 || cardOpacity > 0

  property real scrimProgress: 0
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

  onIsActiveChanged: {
    if (isActive) {
      exitAnim.stop();
      enterAnim.restart();
    } else {
      enterAnim.stop();
      exitAnim.restart();
    }
  }

  Binding {
    target: enterPause
    property: "duration"
    value: ModalService.enterDelay
    restoreMode: Binding.RestoreNone
  }

  property Animation enterAnim: ParallelAnimation {
    NumberAnimation {
      target: root
      property: "scrimProgress"
      to: 1
      duration: Motion.durationShort
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveEffects
    }

    SequentialAnimation {
      PauseAnimation {
        id: enterPause
        duration: 0
      }

      ParallelAnimation {
        NumberAnimation {
          target: root
          property: "cardScale"
          to: 1
          duration: Motion.durationMedium
          easing.type: Easing.Bezier
          easing.bezierCurve: Motion.expressiveSpatial
        }
        NumberAnimation {
          target: root
          property: "cardOpacity"
          to: 1
          duration: Motion.durationShort
          easing.type: Easing.Bezier
          easing.bezierCurve: Motion.expressiveEffects
        }
      }
    }
  }

  property Animation exitAnim: ParallelAnimation {
    NumberAnimation {
      target: root
      property: "scrimProgress"
      to: 0
      duration: Motion.durationShort
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveEffects
    }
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
    PanelWindow {
      id: window
      required property var modelData
      screen: modelData
      color: "transparent"

      readonly property bool isPrimaryScreen: Quickshell.screens.length > 0 && modelData === Quickshell.screens[0]
      readonly property int outerPad: UserInterface.space(width, height, "layout")
      readonly property int maxW: Math.max(260, width - outerPad * 2)
      readonly property int maxH: Math.max(200, height - outerPad * 2)

      visible: root.presented
      exclusionMode: ExclusionMode.Ignore
      mask: root.isActive ? null : noInput

      Region {
        id: noInput
      }

      anchors {
        top: true
        bottom: true
        left: true
        right: true
      }

      WlrLayershell.layer: WlrLayer.Overlay
      WlrLayershell.keyboardFocus: (root.isActive && isPrimaryScreen) ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
      WlrLayershell.namespace: root.namespace

      function focusContent() {
        if (!root.isActive || !window.isPrimaryScreen || !contentLoader.item)
          return;
        card.forceActiveFocus();
        root.openedOnPrimary(contentLoader.item);
      }

      function bindItemDimensions(loadedItem) {
        if (!loadedItem)
          return;
        const obj = loadedItem;
        if (typeof obj.winW !== "undefined")
          obj.winW = Qt.binding(() => window.width);
        if (typeof obj.winH !== "undefined")
          obj.winH = Qt.binding(() => window.height);
      }

      Connections {
        target: root
        function onIsActiveChanged() {
          Qt.callLater(window.focusContent);
        }
      }

      Rectangle {
        anchors.fill: parent
        color: Qt.rgba(Theme.background.r, Theme.background.g, Theme.background.b, root.scrimOpacity)
        opacity: root.scrimProgress

        MouseArea {
          anchors.fill: parent
          onClicked: {
            if (root.closeOnBackdropClick)
              root.dismissed();
          }
        }
      }

      Rectangle {
        id: card
        visible: window.isPrimaryScreen
        focus: window.isPrimaryScreen
        anchors.centerIn: root.anchoredToRect ? undefined : parent

        property real contentImplicitHeight: 0

        readonly property real wantW: root.cardWidthFor(window.width, window.height)
        readonly property real wantH: root.cardHeightFor(window.width, window.height)
        readonly property real contentH: contentImplicitHeight

        width: Math.min(window.maxW, wantW)
        height: Math.min(window.maxH, wantH > 0 ? wantH : Math.max(80, contentH))

        readonly property real targetX: {
          if (!root.anchoredToRect)
            return 0;
          const inset = UserInterface.overviewInset(window.width, window.height, "target");
          const gap = UserInterface.space(window.width, window.height, "gutter");
          const minPad = inset + gap;
          const centered = root.anchorRect.x + (root.anchorRect.width - width) / 2;
          return Math.max(minPad, Math.min(window.width - width - minPad, centered));
        }

        readonly property real targetY: {
          if (!root.anchoredToRect)
            return 0;
          const inset = UserInterface.overviewInset(window.width, window.height, "target");
          const gap = UserInterface.space(window.width, window.height, "gutter");
          const pad = root.anchorMargin > 0 ? root.anchorMargin : (inset + gap);
          if (root.anchorAbove) {
            return Math.max(inset + gap, window.height - pad - height);
          } else {
            return Math.min(window.height - height - (inset + gap), pad);
          }
        }

        x: root.anchoredToRect ? targetX : x
        y: root.anchoredToRect ? targetY : y
        radius: UserInterface.baseRadius
        color: Theme.background
        clip: true
        transformOrigin: root.anchoredToRect ? (root.anchorAbove ? Item.Bottom : Item.Top) : Item.Center

        scale: root.cardScale
        opacity: root.cardOpacity

        Keys.onEscapePressed: event => {
          if (root.closeOnEscape) {
            root.dismissed();
            event.accepted = true;
          }
        }

        MouseArea {
          anchors.fill: parent
          onClicked: card.forceActiveFocus()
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
            card.contentImplicitHeight = implicitHeight;
            window.bindItemDimensions(item);
            Qt.callLater(window.focusContent);
          }
        }
      }
    }
  }
}
