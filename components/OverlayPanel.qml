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
    PanelWindow {
      id: overlayWindow
      required property var modelData
      screen: modelData
      color: "transparent"

      readonly property bool isPrimaryScreen: NiriService.isFocusedScreen(modelData)
      readonly property int layoutSpace: UserInterface.space(width, height, "layout")
      readonly property int maxW: Math.max(260, width - layoutSpace * 2)
      readonly property int maxH: Math.max(200, height - layoutSpace * 2)
      readonly property real inset: UserInterface.overviewInset(width, height, "target")
      readonly property real gap: UserInterface.space(width, height, "gutter")
      readonly property real edgePad: inset + gap
      readonly property bool useAnchor: root.anchoredToRect && root.anchorRect.width > 0

      visible: root.presented && isPrimaryScreen
      exclusionMode: ExclusionMode.Ignore
      mask: (root.open && isPrimaryScreen) ? (root.closeOnBackdropClick ? fullRegion : cardRegion) : noInput

      Region {
        id: noInput
      }

      Region {
        id: fullRegion
        item: backdropArea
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

      MouseArea {
        id: backdropArea
        anchors.fill: parent
        enabled: root.open && root.closeOnBackdropClick && overlayWindow.isPrimaryScreen
        hoverEnabled: enabled
        acceptedButtons: Qt.AllButtons
        onPressed: mouse => {
          root.dismissed();
          mouse.accepted = true;
        }
        onWheel: wheel => wheel.accepted = true
      }

      Rectangle {
        id: card
        focus: true
        anchors.centerIn: overlayWindow.useAnchor ? undefined : parent
        width: Math.min(overlayWindow.maxW, root.cardWidthFor(overlayWindow.width, overlayWindow.height))
        height: Math.min(overlayWindow.maxH, Math.max(80, (contentLoader.item ? contentLoader.item.implicitHeight : 0) + (overlayWindow.layoutSpace * 2)))
        x: {
          if (!overlayWindow.useAnchor)
            return 0;
          const centered = root.anchorRect.x + (root.anchorRect.width - width) / 2;
          return Math.max(overlayWindow.edgePad, Math.min(overlayWindow.width - width - overlayWindow.edgePad, centered));
        }
        y: {
          if (!overlayWindow.useAnchor)
            return 0;
          return Math.max(overlayWindow.edgePad, overlayWindow.height - overlayWindow.edgePad - height);
        }
        radius: UserInterface.baseRadius
        color: Theme.background
        clip: true
        scale: root.cardScale
        opacity: root.cardOpacity
        layer.enabled: root.cardOpacity > 0 && root.cardOpacity < 1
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
              item.winW = Qt.binding(() => overlayWindow.width);
            if (typeof item.winH !== "undefined")
              item.winH = Qt.binding(() => overlayWindow.height);
            if (root.open && overlayWindow.isPrimaryScreen)
              Qt.callLater(overlayWindow.focusContent);
          }
        }
      }
    }
  }
}
