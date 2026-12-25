pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.configs
import qs.components

RowLayout {
  id: root

  property real winW: 0
  property real winH: 0

  property string icon: ""
  property string title: ""
  property string subtitle: ""
  property bool subtitleVisible: false
  property bool active: false
  property bool expandable: false
  property bool expanded: false

  signal clicked
  signal expandClicked

  readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property int gutterSpace: UserInterface.space(winW, winH, "gutter")
  readonly property int tileHeight: UserInterface.size(winW, winH, "displaySmall")
  readonly property int iconPx: UserInterface.size(winW, winH, "bodyLarge")
  readonly property int expandIconPx: UserInterface.size(winW, winH, "bodyWide")
  readonly property int labelFontPx: UserInterface.size(winW, winH, "bodyCompact")
  readonly property int subLabelFontPx: Math.max(9, UserInterface.size(winW, winH, "labelSmall"))

  readonly property real outerRadius: UserInterface.baseRadius
  readonly property real innerRadius: Math.min(5, Math.max(3, Math.round(outerRadius * 0.25)))
  readonly property int pillGap: 2

  readonly property color activeFg: Theme.background
  readonly property color inactiveFg: Theme.text
  readonly property color activeSubFg: Qt.darker(Theme.background, 1.22)
  readonly property color inactiveSubFg: Theme.muted

  Layout.fillWidth: true
  Layout.preferredHeight: tileHeight
  implicitHeight: tileHeight
  spacing: pillGap

  Rectangle {
    id: mainPill
    Layout.fillWidth: true
    Layout.fillHeight: true
    clip: true

    topLeftRadius: root.outerRadius
    bottomLeftRadius: root.outerRadius
    topRightRadius: root.expandable ? root.innerRadius : root.outerRadius
    bottomRightRadius: root.expandable ? root.innerRadius : root.outerRadius

    color: root.active ? Theme.primary : Theme.surface
    scale: tileMouse.pressed ? 0.98 : 1.0

    Behavior on scale {
      NumberAnimation {
        duration: Motion.durationMicro
        easing.type: Easing.Bezier
        easing.bezierCurve: Motion.expressiveSpatial
      }
    }

    HoverPlate {
      radius: mainPill.topLeftRadius
      plateTopLeftRadius: mainPill.topLeftRadius
      plateBottomLeftRadius: mainPill.bottomLeftRadius
      plateTopRightRadius: mainPill.topRightRadius
      plateBottomRightRadius: mainPill.bottomRightRadius
      surfaceColor: root.active ? Qt.lighter(Theme.primary, 1.12) : Theme.overlay
      hovered: tileMouse.containsMouse
      pressed: tileMouse.pressed
      pressedScale: 1.0
    }

    RowLayout {
      anchors {
        fill: parent
        leftMargin: Math.round(root.sectionSpace * 1.15)
        rightMargin: Math.round(root.sectionSpace * 1.0)
      }
      spacing: Math.round(root.gutterSpace * 1.25)

      Item {
        Layout.preferredWidth: root.iconPx + 6
        Layout.preferredHeight: root.iconPx + 6
        Layout.alignment: Qt.AlignVCenter

        Text {
          anchors.centerIn: parent
          text: root.icon
          font.family: UserInterface.iconFont
          font.pixelSize: root.iconPx
          color: root.active ? root.activeFg : root.inactiveFg
          horizontalAlignment: Text.AlignHCenter
          verticalAlignment: Text.AlignVCenter
        }
      }

      ColumnLayout {
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignVCenter
        spacing: 1

        Text {
          Layout.fillWidth: true
          text: root.title
          elide: Text.ElideRight
          font.family: UserInterface.textFont
          font.pixelSize: root.labelFontPx
          font.weight: Font.DemiBold
          color: root.active ? root.activeFg : root.inactiveFg
          lineHeight: 1.08
        }

        Text {
          visible: root.subtitleVisible && root.subtitle.length > 0
          Layout.fillWidth: true
          text: root.subtitle
          elide: Text.ElideRight
          font.family: UserInterface.textFont
          font.pixelSize: root.subLabelFontPx
          font.weight: Font.Medium
          color: root.active ? root.activeSubFg : root.inactiveSubFg
          opacity: root.active ? 0.92 : 0.85
          lineHeight: 1.05
        }
      }
    }

    Ripple {
      id: tileRipple
      cornerRadius: mainPill.topLeftRadius
      topLeftRadius: mainPill.topLeftRadius
      bottomLeftRadius: mainPill.bottomLeftRadius
      topRightRadius: mainPill.topRightRadius
      bottomRightRadius: mainPill.bottomRightRadius
      rippleColor: root.active ? Theme.background : Theme.primary
    }

    MouseArea {
      id: tileMouse
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onPressed: mouse => tileRipple.trigger(mouse.x, mouse.y)
      onClicked: root.clicked()
    }
  }

  Rectangle {
    id: expandPill
    visible: root.expandable
    Layout.preferredWidth: Math.round(root.tileHeight * 0.72)
    Layout.fillHeight: true
    clip: true

    topLeftRadius: root.innerRadius
    bottomLeftRadius: root.innerRadius
    topRightRadius: root.outerRadius
    bottomRightRadius: root.outerRadius

    color: root.active ? Theme.primary : Theme.surface
    scale: expandMouse.pressed ? 0.95 : 1.0

    Behavior on scale {
      NumberAnimation {
        duration: Motion.durationMicro
        easing.type: Easing.Bezier
        easing.bezierCurve: Motion.expressiveSpatial
      }
    }

    HoverPlate {
      radius: expandPill.topRightRadius
      plateTopLeftRadius: expandPill.topLeftRadius
      plateBottomLeftRadius: expandPill.bottomLeftRadius
      plateTopRightRadius: expandPill.topRightRadius
      plateBottomRightRadius: expandPill.bottomRightRadius
      surfaceColor: root.active ? Qt.lighter(Theme.primary, 1.12) : Theme.overlay
      hovered: expandMouse.containsMouse
      pressed: expandMouse.pressed
      pressedScale: 1.0
    }

    Text {
      anchors.centerIn: parent
      text: "chevron_right"
      font.family: UserInterface.iconFont
      font.pixelSize: root.expandIconPx
      color: root.active ? root.activeFg : (expandMouse.containsMouse ? Theme.text : Theme.muted)
      rotation: root.expanded ? 90 : 0

      Behavior on rotation {
        NumberAnimation {
          duration: Motion.durationShort
          easing.type: Easing.Bezier
          easing.bezierCurve: Motion.expressiveSpatial
        }
      }
    }

    Ripple {
      id: expandRipple
      cornerRadius: expandPill.topRightRadius
      topLeftRadius: expandPill.topLeftRadius
      bottomLeftRadius: expandPill.bottomLeftRadius
      topRightRadius: expandPill.topRightRadius
      bottomRightRadius: expandPill.bottomRightRadius
      rippleColor: root.active ? Theme.background : Theme.primary
    }

    MouseArea {
      id: expandMouse
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onPressed: mouse => expandRipple.trigger(mouse.x, mouse.y)
      onClicked: root.expandClicked()
    }
  }
}
