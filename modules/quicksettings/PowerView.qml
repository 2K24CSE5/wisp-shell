pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services
import qs.configs

Item {
  id: powerRoot
  property real winW: 0
  property real winH: 0

  readonly property real layoutSpace: UserInterface.space(winW, winH, "layout")
  readonly property real sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property real gutterSpace: UserInterface.space(winW, winH, "gutter")
  readonly property real iconSize: UserInterface.size(winW, winH, "bodyMedium")
  readonly property real labelFontSize: UserInterface.size(winW, winH, "bodyCompact")
  readonly property real subLabelFontSize: UserInterface.size(winW, winH, "labelMedium")
  readonly property real rowHeight: UserInterface.size(winW, winH, "headlineMedium")

  ColumnLayout {
    anchors {
      fill: parent
      margins: powerRoot.layoutSpace
    }
    spacing: powerRoot.sectionSpace

    Header {
      winW: powerRoot.winW
      winH: powerRoot.winH
      title: "Power"
      titleRole: "bodyLarge"
      onBackClicked: QuickSettingsService.closePopups()
    }

    ColumnLayout {
      Layout.fillWidth: true
      spacing: powerRoot.gutterSpace

      Repeater {
        model: PowerService.actions

        InteractiveSurface {
          id: actionRow
          required property var modelData
          Layout.fillWidth: true
          Layout.preferredHeight: powerRoot.rowHeight
          radius: UserInterface.baseRadius
          color: Theme.surfaceBackdrop
          hoverColor: Theme.subtleTint
          rippleColor: modelData.danger ? Theme.error : Theme.primary
          pressedScale: 0.98
          onClicked: PowerService.run(modelData.id)

          readonly property color fgColor: modelData.danger ? Theme.error : Theme.text

          RowLayout {
            anchors {
              fill: parent
              leftMargin: powerRoot.sectionSpace
              rightMargin: powerRoot.sectionSpace
            }
            spacing: powerRoot.sectionSpace

            Text {
              text: actionRow.modelData.icon
              font.family: UserInterface.iconFont
              font.pixelSize: powerRoot.iconSize
              color: actionRow.fgColor
              Layout.alignment: Qt.AlignVCenter
            }

            ColumnLayout {
              Layout.fillWidth: true
              Layout.alignment: Qt.AlignVCenter
              spacing: 0

              Text {
                Layout.fillWidth: true
                text: actionRow.modelData.title
                elide: Text.ElideRight
                font.family: UserInterface.textFont
                font.pixelSize: powerRoot.labelFontSize
                font.weight: Font.DemiBold
                color: actionRow.fgColor
              }

              Text {
                Layout.fillWidth: true
                text: actionRow.modelData.subtitle
                elide: Text.ElideRight
                font.family: UserInterface.textFont
                font.pixelSize: powerRoot.subLabelFontSize
                color: Theme.muted
              }
            }
          }
        }
      }
    }

    Item {
      Layout.fillHeight: true
    }
  }
}
