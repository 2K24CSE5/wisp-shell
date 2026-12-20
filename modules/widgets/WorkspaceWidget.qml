pragma ComponentBehavior: Bound
import QtQuick
import qs.configs
import qs.services
import qs.components

Widget {
  id: root

  readonly property bool overviewOpen: Boolean(NiriService.overviewOpen)
  readonly property var workspaces: NiriService.workspaces
  readonly property int count: Math.max(1, workspaces.length)

  readonly property int sectionSpace: UserInterface.space(root.winW, root.winH, "section")
  readonly property int gutterSpace: UserInterface.space(root.winW, root.winH, "gutter")

  readonly property int edgeGap: Math.max(4, root.gutterSpace * 2)
  readonly property int edgeWidth: UserInterface.size(root.winW, root.winH, "micro")
  readonly property int edgeRadius: Math.min(4, Math.floor(edgeWidth / 2))
  readonly property int maxColumnHeight: Math.max(UserInterface.size(root.winW, root.winH, "previewHeight"), Math.min(320, Math.round(root.winH * 0.28)))
  readonly property int minEdgeHeight: UserInterface.size(root.winW, root.winH, "micro")
  readonly property int maxEdgeHeight: UserInterface.size(root.winW, root.winH, "titleLarge")
  readonly property int baseEdgeHeight: {
    const totalGaps = Math.max(0, count - 1) * edgeGap;
    const available = Math.max(minEdgeHeight * count, maxColumnHeight - totalGaps);
    const perSegment = Math.floor(available / count);
    return Math.max(minEdgeHeight, Math.min(maxEdgeHeight, perSegment));
  }

  readonly property int pillGap: Math.max(6, Math.round(root.gutterSpace * 1.25))
  readonly property int pillWidth: UserInterface.size(root.winW, root.winH, "labelMedium")
  readonly property int inactivePillHeight: pillWidth
  readonly property int activePillHeight: UserInterface.size(root.winW, root.winH, "titleMedium")

  readonly property int slotSpacing: root.overviewOpen ? root.pillGap : root.edgeGap
  readonly property int expandedWidth: UserInterface.size(root.winW, root.winH, "titleMedium")
  readonly property int collapsedWidth: edgeWidth
  readonly property int widgetWidth: root.overviewOpen ? expandedWidth : collapsedWidth

  readonly property int contentHeight: {
    let total = 0;
    for (let i = 0; i < railColumn.children.length; i++) {
      const child = railColumn.children[i];
      if (child && child.visible && child.height > 0) {
        total += child.height;
      }
    }
    const gaps = Math.max(0, workspaces.length - 1) * slotSpacing;
    return total + gaps;
  }

  readonly property int expandedHeight: Math.max(expandedWidth, contentHeight + sectionSpace)
  readonly property int collapsedHeight: Math.max(expandedWidth, contentHeight)
  readonly property int widgetHeight: root.overviewOpen ? expandedHeight : collapsedHeight
  readonly property int size: widgetWidth

  readonly property bool canShow: NiriService.available && workspaces.length > 0
  insetMultiplier: 0
  available: canShow
  visible: canShow || root.opacity > 0.01
  opacity: root.overviewOpen ? (canShow ? 1.0 : 0.0) : (canShow ? 0.92 : 0.0)
  scale: root.overviewOpen ? (root.revealed ? 1.0 : 0.85) : 1.0

  width: widgetWidth
  height: widgetHeight
  implicitWidth: widgetWidth
  implicitHeight: widgetHeight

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

  Behavior on width {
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

  Column {
    id: railColumn
    z: 2
    anchors {
      left: parent.left
      right: parent.right
      verticalCenter: parent.verticalCenter
    }
    spacing: root.slotSpacing

    Behavior on spacing {
      NumberAnimation {
        duration: Motion.durationMedium
        easing.type: Easing.Bezier
        easing.bezierCurve: Motion.expressiveSpatial
      }
    }

    Repeater {
      model: root.workspaces

      delegate: Item {
        id: wsSlot
        required property var modelData

        readonly property int wsIdx: (modelData && typeof modelData.idx === "number") ? modelData.idx : -1
        readonly property bool isFocused: Boolean(modelData && modelData.is_focused)
        readonly property bool isActive: isFocused || Boolean(modelData && modelData.is_active)

        readonly property int targetWidth: root.overviewOpen ? root.pillWidth : root.edgeWidth
        readonly property int targetHeight: {
          if (root.overviewOpen) {
            return isFocused ? root.activePillHeight : root.inactivePillHeight;
          }
          return isFocused ? Math.min(root.maxEdgeHeight, Math.round(root.baseEdgeHeight * 1.45)) : root.baseEdgeHeight;
        }
        readonly property int targetRadius: root.overviewOpen ? Math.round(targetWidth / 2) : Math.min(root.edgeRadius, Math.floor(targetWidth / 2))
        readonly property real targetX: root.overviewOpen ? Math.round((railColumn.width - targetWidth) / 2) : 0
        readonly property real targetOpacity: {
          if (isFocused)
            return root.overviewOpen ? 1.0 : 0.95;
          if (wsMouse.containsMouse)
            return 0.85;
          if (isActive)
            return root.overviewOpen ? 0.65 : 0.42;
          return root.overviewOpen ? 0.35 : 0.55;
        }

        width: railColumn.width
        height: targetHeight

        Behavior on height {
          NumberAnimation {
            duration: Motion.durationMedium
            easing.type: Easing.Bezier
            easing.bezierCurve: Motion.expressiveSpatial
          }
        }

        Rectangle {
          id: pill
          x: wsSlot.targetX
          anchors.verticalCenter: parent.verticalCenter
          width: wsSlot.targetWidth
          height: parent.height
          radius: wsSlot.targetRadius
          color: wsSlot.isFocused ? Theme.primary : Theme.muted
          opacity: wsSlot.targetOpacity
          scale: 1.0
          transformOrigin: Item.Center

          Behavior on x {
            NumberAnimation {
              duration: Motion.durationMedium
              easing.type: Easing.Bezier
              easing.bezierCurve: Motion.emphasizedDecel
            }
          }

          Behavior on width {
            NumberAnimation {
              duration: Motion.durationMedium
              easing.type: Easing.Bezier
              easing.bezierCurve: Motion.expressiveSpatial
            }
          }

          Behavior on radius {
            NumberAnimation {
              duration: Motion.durationShort
              easing.type: Easing.Bezier
              easing.bezierCurve: Motion.expressiveEffects
            }
          }

          Behavior on opacity {
            NumberAnimation {
              duration: Motion.durationShort
              easing.type: Easing.Bezier
              easing.bezierCurve: Motion.expressiveEffects
            }
          }
        }

        SequentialAnimation {
          id: clickBounceAnim

          NumberAnimation {
            target: pill
            property: "scale"
            to: root.overviewOpen ? 0.86 : 0.78
            duration: Motion.durationMicro
            easing.type: Easing.Bezier
            easing.bezierCurve: Motion.expressiveSpatial
          }

          NumberAnimation {
            target: pill
            property: "scale"
            to: 1.0
            duration: Motion.durationShort
            easing.type: Easing.Bezier
            easing.bezierCurve: Motion.emphasizedDecel
          }
        }

        MouseArea {
          id: wsMouse
          z: 10
          anchors.fill: parent
          anchors.margins: root.overviewOpen ? -Math.round(root.pillGap * 0.35) : -2
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onClicked: {
            clickBounceAnim.restart();
            if (wsSlot.wsIdx >= 0)
              NiriService.focusWorkspace(wsSlot.wsIdx);
          }
        }
      }
    }
  }
}
