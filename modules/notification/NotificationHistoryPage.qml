pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.configs
import qs.services
import qs.components

Item {
  id: root

  property real winW: 0
  property real winH: 0

  readonly property int layoutSpace: UserInterface.space(winW, winH, "layout")
  readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property int gutterSpace: UserInterface.space(winW, winH, "gutter")
  readonly property int headerFontSize: UserInterface.size(winW, winH, "bodyLarge")
  readonly property int iconSize: UserInterface.size(winW, winH, "bodyLarge")
  readonly property int emptyIconSize: UserInterface.size(winW, winH, "titleLarge")
  readonly property int labelFontSize: UserInterface.size(winW, winH, "labelMedium")

  Rectangle {
    id: historySearchBar
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.top: parent.top
    height: UserInterface.size(root.winW, root.winH, "headlineSmall")
    radius: UserInterface.baseRadius
    color: Theme.surface
    visible: opacity > 0.01
    opacity: NotificationHistoryService.isEmpty ? 0.0 : 1.0

    Behavior on opacity {
      EffectAnimation {}
    }

    RowLayout {
      anchors.fill: parent
      anchors.leftMargin: root.sectionSpace
      anchors.rightMargin: root.gutterSpace
      spacing: root.gutterSpace

      Text {
        text: "search"
        font.family: UserInterface.iconFont
        font.pixelSize: root.iconSize
        color: Theme.muted
        Layout.alignment: Qt.AlignVCenter
      }

      TextInput {
        id: historySearchInput
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignVCenter
        color: Theme.text
        selectionColor: Theme.primary
        selectedTextColor: Theme.background
        font.family: UserInterface.textFont
        font.pixelSize: root.labelFontSize
        verticalAlignment: Text.AlignVCenter
        clip: true
        text: NotificationHistoryService.searchQuery
        onTextEdited: NotificationHistoryService.searchQuery = text

        Text {
          anchors.fill: parent
          verticalAlignment: Text.AlignVCenter
          text: "Search history..."
          font: historySearchInput.font
          color: Theme.muted
          visible: historySearchInput.text.length === 0
        }
      }

      IconButton {
        visible: NotificationHistoryService.searchQuery.length > 0
        Layout.preferredWidth: UserInterface.size(root.winW, root.winH, "titleMedium")
        Layout.preferredHeight: UserInterface.size(root.winW, root.winH, "titleMedium")
        Layout.alignment: Qt.AlignVCenter
        winW: root.winW
        winH: root.winH
        icon: "close"
        buttonSize: UserInterface.size(root.winW, root.winH, "titleMedium")
        iconSize: root.iconSize
        backgroundColor: "transparent"
        iconColor: Theme.muted
        hoverIconColor: Theme.text
        onClicked: {
          NotificationHistoryService.clearSearch();
          historySearchInput.forceActiveFocus();
        }
      }
    }
  }

  Item {
    id: historyEmptyState
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.top: NotificationHistoryService.isEmpty ? parent.top : historySearchBar.bottom
    anchors.bottom: parent.bottom
    visible: opacity > 0.01
    opacity: (NotificationHistoryService.isEmpty || NotificationHistoryService.filteredItems.length === 0) ? 1.0 : 0.0

    Behavior on opacity {
      EffectAnimation {}
    }

    ColumnLayout {
      anchors.centerIn: parent
      spacing: root.sectionSpace

      Text {
        Layout.alignment: Qt.AlignHCenter
        text: NotificationHistoryService.isEmpty ? "history" : "search_off"
        font.family: UserInterface.iconFont
        font.pixelSize: root.emptyIconSize
        color: Theme.muted
      }

      Text {
        Layout.alignment: Qt.AlignHCenter
        text: NotificationHistoryService.isEmpty ? "No history yet" : "No matches"
        font.family: UserInterface.textFont
        font.pixelSize: root.headerFontSize
        font.weight: Font.DemiBold
        color: Theme.text
      }

      Text {
        Layout.alignment: Qt.AlignHCenter
        text: NotificationHistoryService.isEmpty ? "Dismissed notifications will appear here" : "Try a different search term"
        font.family: UserInterface.textFont
        font.pixelSize: root.labelFontSize
        color: Theme.muted
      }
    }
  }

  ListView {
    id: historyList
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.top: historySearchBar.bottom
    anchors.topMargin: root.sectionSpace
    anchors.bottom: parent.bottom
    clip: true
    visible: opacity > 0.01
    opacity: (!NotificationHistoryService.isEmpty && NotificationHistoryService.filteredItems.length > 0) ? 1.0 : 0.0
    model: NotificationHistoryService.filteredItems
    spacing: root.sectionSpace

    Behavior on opacity {
      EffectAnimation {}
    }

    displaced: Transition {
      SpatialAnimation {
        properties: "x,y"
      }
    }

    SmoothScroll {}

    delegate: Rectangle {
      id: historyCard
      required property var modelData
      required property int index
      readonly property bool isCritical: Boolean(modelData && modelData.critical)
      readonly property string appName: modelData && modelData.appName ? modelData.appName : "System"
      readonly property string appIcon: modelData && modelData.appIcon ? modelData.appIcon : ""
      readonly property string summary: modelData && modelData.summary ? modelData.summary : ""
      readonly property string body: modelData && modelData.body ? modelData.body : ""
      readonly property int iconSize: UserInterface.size(root.winW, root.winH, "bodyLarge")
      readonly property int btnSize: UserInterface.size(root.winW, root.winH, "titleMedium")
      readonly property int titleSize: UserInterface.size(root.winW, root.winH, "bodyCompact")
      property bool expanded: false
      readonly property bool hasExpandableBody: body.length > 0 && (historyBodyMeasure.truncated || historyBodyLabel.implicitHeight > historyBodyMeasure.implicitHeight + 1)

      width: historyList.width
      implicitHeight: historyCol.implicitHeight + root.sectionSpace * 2
      radius: UserInterface.baseRadius
      color: Theme.surface

      ColumnLayout {
        id: historyCol
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.leftMargin: root.layoutSpace
        anchors.rightMargin: root.layoutSpace
        anchors.topMargin: root.sectionSpace
        spacing: root.gutterSpace

        RowLayout {
          Layout.fillWidth: true
          Layout.preferredHeight: historyCard.btnSize
          spacing: root.gutterSpace

          Item {
            Layout.preferredWidth: historyCard.iconSize
            Layout.preferredHeight: historyCard.iconSize
            Layout.alignment: Qt.AlignVCenter

            Image {
              id: histIconImg
              anchors.centerIn: parent
              width: historyCard.iconSize
              height: historyCard.iconSize
              source: NotificationService.iconSourceFor(historyCard.appIcon)
              sourceSize: Qt.size(historyCard.iconSize * 2, historyCard.iconSize * 2)
              smooth: true
              mipmap: true
              visible: !historyCard.isCritical && !NotificationService.isNiri(historyCard.appName) && status === Image.Ready
            }

            Text {
              anchors.centerIn: parent
              visible: historyCard.isCritical || NotificationService.isNiri(historyCard.appName) || histIconImg.status !== Image.Ready
              text: historyCard.isCritical ? "priority_high" : NotificationService.fallbackIconForApp(historyCard.appName)
              font.family: UserInterface.iconFont
              font.pixelSize: historyCard.iconSize
              color: historyCard.isCritical ? Theme.error : Theme.text
            }
          }

          Text {
            text: historyCard.summary.length > 0 ? historyCard.summary : historyCard.appName
            textFormat: Text.PlainText
            font.family: UserInterface.textFont
            font.pixelSize: historyCard.titleSize
            font.weight: Font.Medium
            color: historyCard.isCritical ? Theme.error : Theme.text
            maximumLineCount: 1
            elide: Text.ElideRight
            verticalAlignment: Text.AlignVCenter
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
          }

          Text {
            text: NotificationService.relativeTimeFromMs(historyCard.modelData ? historyCard.modelData.receivedAt : 0)
            font.family: UserInterface.textFont
            font.pixelSize: root.labelFontSize
            color: Theme.muted
            verticalAlignment: Text.AlignVCenter
            Layout.alignment: Qt.AlignVCenter
            Layout.rightMargin: root.gutterSpace
          }

          IconButton {
            Layout.preferredWidth: historyCard.btnSize
            Layout.preferredHeight: historyCard.btnSize
            Layout.alignment: Qt.AlignVCenter
            winW: root.winW
            winH: root.winH
            icon: "close"
            buttonSize: historyCard.btnSize
            iconSize: historyCard.iconSize
            backgroundColor: "transparent"
            iconColor: Theme.muted
            hoverIconColor: Theme.text
            onClicked: NotificationHistoryService.remove(historyCard.index)
          }
        }

        Item {
          id: historyBodyClip
          visible: historyCard.body.length > 0
          Layout.fillWidth: true
          Layout.rightMargin: historyCard.btnSize + root.gutterSpace
          Layout.topMargin: -Math.max(0, Math.round((historyCard.btnSize - historyCard.titleSize) / 2) - root.gutterSpace)
          Layout.preferredHeight: historyCard.expanded ? historyBodyLabel.implicitHeight : Math.min(historyBodyLabel.implicitHeight, historyBodyMeasure.implicitHeight)
          clip: true

          property bool userToggled: false

          Behavior on Layout.preferredHeight {
            enabled: historyBodyClip.userToggled
            SpatialAnimation {
              duration: Motion.durationMedium
            }
          }

          Text {
            id: historyBodyMeasure
            visible: false
            width: parent.width
            text: historyCard.body
            textFormat: Text.PlainText
            font.family: UserInterface.textFont
            font.pixelSize: root.labelFontSize
            wrapMode: Text.WordWrap
            maximumLineCount: 3
            elide: Text.ElideRight
          }

          Text {
            id: historyBodyLabel
            width: parent.width
            text: historyCard.body
            textFormat: Text.PlainText
            font.family: UserInterface.textFont
            font.pixelSize: root.labelFontSize
            color: Theme.muted
            wrapMode: Text.WordWrap
          }

          MouseArea {
            anchors.fill: parent
            enabled: historyCard.hasExpandableBody
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: {
              historyBodyClip.userToggled = true;
              historyCard.expanded = !historyCard.expanded;
            }
          }
        }

        Text {
          visible: historyCard.hasExpandableBody
          Layout.topMargin: root.gutterSpace
          text: historyCard.expanded ? "Show less" : "Show more"
          font.family: UserInterface.textFont
          font.pixelSize: root.labelFontSize
          font.weight: Font.Medium
          color: historyShowMoreMouse.containsMouse ? Theme.text : Theme.primary

          MouseArea {
            id: historyShowMoreMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
              historyBodyClip.userToggled = true;
              historyCard.expanded = !historyCard.expanded;
            }
          }
        }
      }
    }
  }
}
