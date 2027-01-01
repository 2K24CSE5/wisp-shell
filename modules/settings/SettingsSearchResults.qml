pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services
import qs.configs

ColumnLayout {
  id: root

  property real winW: 0
  property real winH: 0

  readonly property real sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property real gutterSpace: UserInterface.space(winW, winH, "gutter")
  readonly property real resultRowHeight: UserInterface.size(winW, winH, "headlineMedium")
  readonly property real resultIconSize: UserInterface.size(winW, winH, "bodyMedium")
  readonly property real resultTitleSize: UserInterface.size(winW, winH, "bodyCompact")
  readonly property real resultMetaSize: UserInterface.size(winW, winH, "labelMedium")

  spacing: root.sectionSpace

  EmptyState {
    visible: SettingsService.searchResults.length === 0
    Layout.fillWidth: true
    Layout.fillHeight: true
    winW: root.winW
    winH: root.winH
    icon: "search_off"
    title: "No matching settings"
  }

  Flickable {
    visible: SettingsService.searchResults.length > 0
    Layout.fillWidth: true
    Layout.fillHeight: true
    contentWidth: width
    contentHeight: searchResultsCol.implicitHeight
    clip: true

    SmoothScroll {}

    ColumnLayout {
      id: searchResultsCol
      width: parent.width
      spacing: root.gutterSpace

      Repeater {
        model: SettingsService.searchResults

        InteractiveSurface {
          id: resultRow
          required property var modelData
          Layout.fillWidth: true
          Layout.preferredHeight: root.resultRowHeight
          radius: UserInterface.baseRadius
          color: Theme.surfaceBackdrop
          hoverColor: Theme.subtleTint
          rippleColor: Theme.primary
          pressedScale: 0.985
          onClicked: SettingsService.openSearchResult(modelData)

          RowLayout {
            anchors {
              fill: parent
              leftMargin: root.sectionSpace
              rightMargin: root.sectionSpace
            }
            spacing: root.sectionSpace

            Text {
              text: resultRow.modelData.icon
              font.family: UserInterface.iconFont
              font.pixelSize: root.resultIconSize
              color: Theme.text
              Layout.alignment: Qt.AlignVCenter
            }

            ColumnLayout {
              Layout.fillWidth: true
              Layout.alignment: Qt.AlignVCenter
              spacing: 0

              Text {
                Layout.fillWidth: true
                text: resultRow.modelData.title
                elide: Text.ElideRight
                font.family: UserInterface.textFont
                font.pixelSize: root.resultTitleSize
                font.weight: Font.DemiBold
                color: Theme.text
              }

              Text {
                Layout.fillWidth: true
                text: resultRow.modelData.subtitle
                elide: Text.ElideRight
                font.family: UserInterface.textFont
                font.pixelSize: root.resultMetaSize
                color: Theme.muted
              }
            }

            Text {
              text: resultRow.modelData.tabTitle
              font.family: UserInterface.textFont
              font.pixelSize: root.resultMetaSize
              font.weight: Font.Medium
              color: Theme.muted
              Layout.alignment: Qt.AlignVCenter
            }
          }
        }
      }
    }
  }
}
