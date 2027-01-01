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
  property string namespace: "wisp-overlay"
  property bool closeOnBackdropClick: false
  property bool closeOnEscape: true
  property bool closeOnOverview: false
  property bool anchoredToRect: false
  property rect anchorRect: Qt.rect(0, 0, 0, 0)
  property var cardWidthFor: (w, h) => 420

  default property Component contentComponent

  signal dismissed
  signal openedOnPrimary(var item)

  readonly property bool presented: open || cardOpacity > 0
  property real cardOpacity: 0
  property real cardScale: 0.95

  onOpenChanged: {
    if (Config.blurEnabled) {
      enterAnim.stop();
      exitAnim.stop();
      cardScale = 1;
      cardOpacity = open ? 1 : 0;
      return;
    }
    if (open) {
      exitAnim.stop();
      enterAnim.restart();
    } else {
      enterAnim.stop();
      exitAnim.restart();
    }
  }

  Connections {
    target: NiriService
    enabled: root.closeOnOverview
    function onOverviewOpenChanged() {
      if (root.open)
        root.dismissed();
    }
  }

  ParallelAnimation {
    id: enterAnim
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

  ParallelAnimation {
    id: exitAnim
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
        visible: root.presented && root.closeOnBackdropClick
        exclusionMode: ExclusionMode.Ignore
        mask: root.open ? scrimRegion : noScrimInput

        Region {
          id: noScrimInput
        }

        Region {
          id: scrimRegion
          item: backdropArea

          Region {
            intersection: Intersection.Subtract
            x: overlayWindow.cardScreenX
            y: overlayWindow.cardScreenY
            width: overlayWindow.isPrimaryScreen ? overlayWindow.cardW : 0
            height: overlayWindow.isPrimaryScreen ? overlayWindow.cardH : 0
          }
        }

        anchors {
          top: true
          bottom: true
          left: true
          right: true
        }

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        WlrLayershell.namespace: root.namespace + "-scrim"

        MouseArea {
          id: backdropArea
          anchors.fill: parent
          enabled: root.open && root.closeOnBackdropClick
          hoverEnabled: enabled
          acceptedButtons: Qt.AllButtons
          onPressed: mouse => {
            root.dismissed();
            mouse.accepted = true;
          }
          onWheel: wheel => wheel.accepted = true
        }
      }

      PanelWindow {
        id: overlayWindow
        readonly property var modelData: perScreen.modelData
        screen: modelData
        color: "transparent"

        readonly property bool isPrimaryScreen: NiriService.isFocusedScreen(modelData)
        readonly property real screenW: (modelData && modelData.width > 0) ? modelData.width : 1440
        readonly property real screenH: (modelData && modelData.height > 0) ? modelData.height : 900
        readonly property int layoutSpace: UserInterface.space(screenW, screenH, "layout")
        readonly property int maxW: Math.max(260, screenW - layoutSpace * 2)
        readonly property int maxH: Math.max(200, screenH - layoutSpace * 2)
        readonly property real inset: UserInterface.overviewInset(screenW, screenH, "target")
        readonly property real gap: UserInterface.space(screenW, screenH, "gutter")
        readonly property real edgePad: inset + gap
        readonly property bool useAnchor: root.anchoredToRect && root.anchorRect.width > 0
        readonly property int cardW: Math.round(Math.min(maxW, root.cardWidthFor(screenW, screenH)))
        readonly property int cardH: Math.round(Math.min(maxH, Math.max(80, (contentLoader.item ? contentLoader.item.implicitHeight : 0) + (layoutSpace * 2))))
        readonly property real targetX: {
          if (!useAnchor)
            return 0;
          const centered = root.anchorRect.x + (root.anchorRect.width - cardW) / 2;
          return Math.max(edgePad, Math.min(screenW - cardW - edgePad, centered));
        }

        readonly property int cardScreenX: {
          if (!useAnchor)
            return Math.round((screenW - cardW) / 2);
          return Math.round(targetX);
        }

        readonly property int cardScreenY: {
          if (!useAnchor)
            return Math.round((screenH - cardH) / 2);
          return Math.round(screenH - edgePad - cardH);
        }

        visible: root.presented && isPrimaryScreen
        exclusionMode: ExclusionMode.Ignore
        implicitWidth: cardW
        implicitHeight: cardH

        anchors {
          left: overlayWindow.useAnchor
          bottom: overlayWindow.useAnchor
        }

        margins {
          left: overlayWindow.useAnchor ? Math.round(overlayWindow.targetX) : 0
          bottom: overlayWindow.useAnchor ? Math.round(overlayWindow.edgePad) : 0
        }

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: (root.open && isPrimaryScreen) ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
        WlrLayershell.namespace: root.namespace

        function focusContent(): void {
          if (!root.open || !isPrimaryScreen)
            return;
          card.forceActiveFocus();
          if (contentLoader.item)
            root.openedOnPrimary(contentLoader.item);
        }

        onVisibleChanged: {
          if (visible && root.open)
            Qt.callLater(overlayWindow.focusContent);
        }

        Rectangle {
          id: card
          focus: true
          anchors.fill: parent
          radius: UserInterface.baseRadius
          color: Theme.backdrop
          clip: true
          scale: Config.blurEnabled ? 1.0 : root.cardScale
          opacity: Config.blurEnabled ? 1.0 : root.cardOpacity
          layer.enabled: !Config.blurEnabled && root.cardOpacity > 0 && root.cardOpacity < 1
          layer.smooth: true

          Keys.onEscapePressed: event => {
            if (root.closeOnEscape) {
              root.dismissed();
              event.accepted = true;
            }
          }

          MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onPressed: mouse => mouse.accepted = true
          }

          Loader {
            id: contentLoader
            active: overlayWindow.isPrimaryScreen && root.presented
            anchors {
              left: parent.left
              right: parent.right
              top: parent.top
              margins: overlayWindow.layoutSpace
            }
            sourceComponent: root.contentComponent
            onLoaded: {
              if (!item)
                return;
              if (typeof item.winW !== "undefined")
                item.winW = Qt.binding(() => overlayWindow.screenW);
              if (typeof item.winH !== "undefined")
                item.winH = Qt.binding(() => overlayWindow.screenH);
              if (root.open && overlayWindow.isPrimaryScreen)
                Qt.callLater(overlayWindow.focusContent);
            }
          }
        }
      }
    }
  }
}
