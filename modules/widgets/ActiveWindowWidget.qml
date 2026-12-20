pragma ComponentBehavior: Bound
import QtQuick
import qs.configs
import qs.services
import qs.components

Widget {
  id: root

  readonly property bool overviewOpen: Boolean(NiriService.overviewOpen)

  readonly property var wsWindows: {
    if (typeof NiriService.workspaceWindows !== "undefined")
      return NiriService.workspaceWindows;
    return Array.isArray(NiriService.windows) ? NiriService.windows : [];
  }

  readonly property int count: Math.max(1, wsWindows.length)

  readonly property int sectionSpace: UserInterface.space(root.winW, root.winH, "section")
  readonly property int gutterSpace: UserInterface.space(root.winW, root.winH, "gutter")
  readonly property int menuGap: root.gutterSpace * 2

  readonly property int segmentGap: Math.max(3, root.gutterSpace)
  readonly property int segmentHeight: UserInterface.size(root.winW, root.winH, "micro")
  readonly property int segmentRadius: Math.min(4, Math.floor(segmentHeight / 2))
  readonly property int minSegmentWidth: UserInterface.size(root.winW, root.winH, "bodyMedium")
  readonly property int maxSegmentWidth: UserInterface.size(root.winW, root.winH, "displayLarge")
  readonly property int maxStripWidth: Math.max(180, Math.min(540, Math.round(root.winW * 0.32)))
  readonly property int captionFontPx: UserInterface.size(root.winW, root.winH, "labelSmall")

  readonly property int segmentWidth: {
    const totalGaps = Math.max(0, count - 1) * segmentGap;
    const available = Math.max(minSegmentWidth * count, maxStripWidth - totalGaps);
    const perSegment = Math.floor(available / count);
    return Math.max(minSegmentWidth, Math.min(maxSegmentWidth, perSegment));
  }

  readonly property int stripWidth: (wsWindows.length * segmentWidth) + (Math.max(0, wsWindows.length - 1) * segmentGap)

  property int menuWindowId: -1
  property real menuAnchorX: 0

  readonly property bool hasWindows: {
    if (typeof NiriService.hasWindows === "boolean")
      return NiriService.hasWindows;
    return wsWindows.length > 0;
  }

  readonly property bool canShow: hasWindows && !root.overviewOpen

  insetMultiplier: 0
  available: hasWindows
  visible: canShow || root.opacity > 0.01
  opacity: canShow ? 0.92 : 0.0
  scale: canShow ? 1.0 : 0.85
  transformOrigin: Item.Bottom

  width: stripWidth + sectionSpace
  height: canShow ? segmentHeight : 0
  implicitWidth: width
  implicitHeight: segmentHeight

  onOverviewOpenChanged: {
    if (overviewOpen)
      menuWindowId = -1;
  }

  onVisibleChanged: {
    if (!visible)
      menuWindowId = -1;
  }

  Component.onCompleted: {
    if (root.mouseArea) {
      root.mouseArea.enabled = false;
      root.mouseArea.hoverEnabled = false;
      root.mouseArea.visible = false;
    }
  }

  Behavior on opacity {
    NumberAnimation {
      duration: Motion.durationMedium
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveEffects
    }
  }

  Behavior on scale {
    NumberAnimation {
      duration: Motion.durationMedium
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveSpatial
    }
  }

  Behavior on height {
    NumberAnimation {
      duration: Motion.durationMedium
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveSpatial
    }
  }

  Rectangle {
    id: menuPopup
    visible: root.menuWindowId >= 0 && root.canShow
    z: 20
    width: Math.max(120, closeLabel.implicitWidth + root.menuGap * 2)
    height: Math.max(28, closeLabel.implicitHeight + 10)
    x: Math.max(0, Math.min(root.width - width, root.menuAnchorX - width / 2))
    anchors.bottom: segmentRow.top
    anchors.bottomMargin: root.segmentGap * 2
    radius: UserInterface.baseRadius
    color: Theme.background

    Text {
      id: closeLabel
      anchors.centerIn: parent
      text: "Close Window"
      font.family: UserInterface.textFont
      font.pixelSize: root.captionFontPx
      font.weight: Font.Medium
      color: Theme.text
    }

    MouseArea {
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: {
        const targetId = root.menuWindowId;
        root.menuWindowId = -1;
        if (targetId >= 0 && typeof NiriService.closeWindow === "function")
          NiriService.closeWindow(targetId);
      }
    }
  }

  Row {
    id: segmentRow
    z: 5
    anchors {
      horizontalCenter: parent.horizontalCenter
      bottom: parent.bottom
      bottomMargin: 0
    }
    spacing: root.segmentGap

    Repeater {
      model: root.wsWindows

      delegate: Rectangle {
        id: segment
        required property var modelData

        readonly property int windowId: (modelData && typeof modelData.id === "number") ? modelData.id : -1
        readonly property bool isCurrent: Boolean(modelData && modelData.is_focused)
        readonly property bool isUrgent: Boolean(modelData && modelData.is_urgent)

        width: root.segmentWidth
        height: root.segmentHeight
        radius: Math.min(root.segmentRadius, Math.floor(height / 2))
        color: isUrgent ? Theme.error : (isCurrent ? Theme.primary : Theme.muted)
        opacity: isCurrent ? 0.95 : (segMouse.containsMouse ? 0.85 : 0.55)

        Behavior on width {
          NumberAnimation {
            duration: Motion.durationMedium
            easing.type: Easing.Bezier
            easing.bezierCurve: Motion.expressiveSpatial
          }
        }

        Behavior on opacity {
          NumberAnimation {
            duration: Motion.durationShort
            easing.type: Easing.Bezier
            easing.bezierCurve: Motion.expressiveEffects
          }
        }

        MouseArea {
          id: segMouse
          anchors.fill: parent
          anchors.margins: -3
          acceptedButtons: Qt.LeftButton | Qt.RightButton
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onClicked: mouse => {
            if (segment.windowId < 0)
              return;
            if (mouse.button === Qt.RightButton) {
              if (root.menuWindowId === segment.windowId) {
                root.menuWindowId = -1;
              } else {
                const pos = segment.mapToItem(root, segment.width / 2, 0);
                root.menuAnchorX = pos.x;
                root.menuWindowId = segment.windowId;
              }
            } else {
              root.menuWindowId = -1;
              if (typeof NiriService.focusWindow === "function")
                NiriService.focusWindow(segment.windowId);
            }
          }
        }
      }
    }
  }
}
