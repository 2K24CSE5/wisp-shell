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
  property bool compact: false

  signal clicked
  signal expandClicked

  readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property int gutterSpace: UserInterface.space(winW, winH, "gutter")
  readonly property int tileHeight: UserInterface.size(winW, winH, "displaySmall")
  readonly property int expandWidth: UserInterface.size(winW, winH, "titleLarge")
  readonly property int iconPx: UserInterface.size(winW, winH, "bodyLarge")
  readonly property int expandIconPx: UserInterface.size(winW, winH, "bodyWide")
  readonly property int labelFontPx: UserInterface.size(winW, winH, "bodyCompact")
  readonly property int subLabelFontPx: UserInterface.size(winW, winH, "labelSmall")

  readonly property real outerRadius: UserInterface.baseRadius
  readonly property real innerRadius: UserInterface.innerRadius

  readonly property color activeFg: Theme.background
  readonly property color inactiveFg: Theme.text
  readonly property color activeSubFg: Qt.rgba(Theme.background.r, Theme.background.g, Theme.background.b, 0.78)
  readonly property color inactiveSubFg: Theme.muted

  Layout.fillWidth: true
  Layout.preferredHeight: tileHeight
  implicitHeight: tileHeight
  spacing: gutterSpace

  InteractiveSurface {
    id: mainTile
    Layout.fillWidth: true
    Layout.fillHeight: true
    topLeftRadius: root.outerRadius
    bottomLeftRadius: root.outerRadius
    topRightRadius: root.expandable ? root.innerRadius : root.outerRadius
    bottomRightRadius: root.expandable ? root.innerRadius : root.outerRadius
    color: root.active ? Theme.primaryBackdrop : Theme.surfaceBackdrop
    hoverColor: root.active ? Qt.lighter(Theme.primary, 1.08) : Theme.subtleTint
    rippleColor: root.active ? Theme.background : Theme.primary
    pressedScale: 0.97
    onClicked: root.clicked()

    RowLayout {
      visible: !root.compact
      anchors {
        fill: parent
        leftMargin: root.sectionSpace
        rightMargin: root.sectionSpace
      }
      spacing: root.sectionSpace

      Text {
        Layout.alignment: Qt.AlignVCenter
        text: root.icon
        font.family: UserInterface.iconFont
        font.pixelSize: root.iconPx
        color: root.active ? root.activeFg : root.inactiveFg
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
      }

      ColumnLayout {
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignVCenter
        spacing: 0

        Text {
          Layout.fillWidth: true
          text: root.title
          elide: Text.ElideRight
          font.family: UserInterface.textFont
          font.pixelSize: root.labelFontPx
          font.weight: Font.DemiBold
          color: root.active ? root.activeFg : root.inactiveFg
          verticalAlignment: Text.AlignVCenter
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
          verticalAlignment: Text.AlignVCenter
        }
      }
    }

    ColumnLayout {
      visible: root.compact
      anchors.centerIn: parent
      width: parent.width - (root.sectionSpace * 2)
      spacing: root.gutterSpace

      Text {
        Layout.alignment: Qt.AlignHCenter
        text: root.icon
        font.family: UserInterface.iconFont
        font.pixelSize: root.iconPx
        color: root.active ? root.activeFg : root.inactiveFg
      }

      Text {
        Layout.fillWidth: true
        horizontalAlignment: Text.AlignHCenter
        text: root.title
        elide: Text.ElideRight
        font.family: UserInterface.textFont
        font.pixelSize: root.subLabelFontPx
        font.weight: Font.DemiBold
        color: root.active ? root.activeFg : root.inactiveFg
      }
    }
  }

  IconButton {
    id: expandButton
    visible: root.expandable
    winW: root.winW
    winH: root.winH
    Layout.preferredWidth: root.expandWidth
    Layout.fillHeight: true
    buttonSize: root.tileHeight
    icon: "chevron_right"
    iconSize: root.expandIconPx
    active: root.active
    backgroundColor: Theme.surfaceBackdrop
    inactiveHoverColor: Theme.subtleTint
    inactiveRippleColor: Theme.primary
    iconColor: Theme.muted
    hoverIconColor: Theme.text
    activeColor: Theme.primary
    activeHoverColor: Qt.lighter(Theme.primary, 1.08)
    activeIconColor: Theme.background
    activeRippleColor: Theme.background
    topLeftRadius: root.innerRadius
    bottomLeftRadius: root.innerRadius
    topRightRadius: root.outerRadius
    bottomRightRadius: root.outerRadius
    onClicked: root.expandClicked()
  }
}
