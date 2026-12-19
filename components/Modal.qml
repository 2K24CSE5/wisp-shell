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
        duration: ModalService.enterDelay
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
      readonly property int outerPad: UserInterface.layoutSpacing(width, height)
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
        anchors.centerIn: parent

        readonly property real wantW: root.cardWidthFor(window.width, window.height)
        readonly property real wantH: root.cardHeightFor(window.width, window.height)
        readonly property real contentH: contentLoader.item ? contentLoader.item.implicitHeight : 0

        width: Math.min(window.maxW, wantW)
        height: Math.min(window.maxH, wantH > 0 ? wantH : Math.max(80, contentH))
        radius: UserInterface.baseRadius
        color: Theme.background
        clip: true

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

        Loader {
          id: contentLoader
          anchors.fill: parent
          active: window.isPrimaryScreen && root.presented
          sourceComponent: root.contentComponent

          onLoaded: {
            if (!item)
              return;
            if (item.hasOwnProperty("winW"))
              item.winW = Qt.binding(() => window.width);
            if (item.hasOwnProperty("winH"))
              item.winH = Qt.binding(() => window.height);
            Qt.callLater(window.focusContent);
          }
        }
      }
    }
  }
}
