pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.configs
import qs.services
import qs.components

ColumnLayout {
  id: root

  property real winW: 0
  property real winH: 0

  readonly property int layoutSpace: UserInterface.space(winW, winH, "layout")
  readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property int gutterSpace: UserInterface.space(winW, winH, "gutter")
  readonly property int actionSize: UserInterface.size(winW, winH, "titleLarge")
  readonly property int headerFontSize: UserInterface.size(winW, winH, "bodyLarge")
  readonly property int iconSize: UserInterface.size(winW, winH, "bodyLarge")
  readonly property int emptyIconSize: UserInterface.size(winW, winH, "titleLarge")
  readonly property int labelFontSize: UserInterface.size(winW, winH, "labelMedium")

  property bool viewingHistory: false
  property real viewProgress: viewingHistory ? 1.0 : 0.0
  readonly property int viewShiftPx: Math.max(8, Math.round(root.sectionSpace * 1.25))

  Behavior on viewProgress {
    NumberAnimation {
      duration: Motion.durationMedium
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveSpatial
    }
  }

  spacing: sectionSpace

  Connections {
    target: NotificationService
    function onUnreadCountChanged(): void {
      if (NotificationService.isEmpty)
        groupScroll.stopMomentum();
    }
    function onCenterOpenChanged(): void {
      if (!NotificationService.centerOpen)
        root.viewingHistory = false;
    }
  }

  RowLayout {
    id: headerRow
    Layout.fillWidth: true
    Layout.topMargin: root.layoutSpace
    Layout.leftMargin: root.layoutSpace
    Layout.rightMargin: root.layoutSpace
    spacing: root.sectionSpace

    Item {
      Layout.fillWidth: true
      Layout.preferredHeight: root.actionSize
      Layout.alignment: Qt.AlignVCenter
      clip: true

      Text {
        anchors.verticalCenter: parent.verticalCenter
        x: -root.viewShiftPx * root.viewProgress
        opacity: 1.0 - root.viewProgress
        text: "Notifications"
        font.family: UserInterface.textFont
        font.pixelSize: root.headerFontSize
        font.weight: Font.Bold
        color: Theme.text
      }

      Text {
        anchors.verticalCenter: parent.verticalCenter
        x: root.viewShiftPx * (1.0 - root.viewProgress)
        opacity: root.viewProgress
        text: "History"
        font.family: UserInterface.textFont
        font.pixelSize: root.headerFontSize
        font.weight: Font.Bold
        color: Theme.text
      }
    }

    RowLayout {
      id: headerActions
      readonly property bool showClear: root.viewingHistory ? !NotificationService.isHistoryEmpty : (!NotificationService.isEmpty && !NotificationService.clearingAll)
      Layout.alignment: Qt.AlignVCenter
      spacing: root.gutterSpace

      InteractiveSurface {
        id: clearAllBtn
        visible: opacity > 0.01
        opacity: headerActions.showClear ? 1.0 : 0.0
        interactive: headerActions.showClear
        implicitWidth: clearRow.implicitWidth + root.sectionSpace * 2
        Layout.preferredHeight: root.actionSize
        topLeftRadius: UserInterface.baseRadius
        bottomLeftRadius: UserInterface.baseRadius
        topRightRadius: UserInterface.innerRadius
        bottomRightRadius: UserInterface.innerRadius
        color: Theme.surface
        hoverColor: Theme.overlay
        rippleColor: Theme.primary
        pressedScale: 0.94
        onClicked: {
          if (root.viewingHistory)
            NotificationService.clearHistory();
          else
            NotificationService.requestClearAll(Motion.durationShort);
        }

        Behavior on opacity {
          NumberAnimation {
            duration: Motion.durationShort
            easing.type: Easing.Bezier
            easing.bezierCurve: Motion.expressiveEffects
          }
        }

        RowLayout {
          id: clearRow
          anchors.centerIn: parent
          spacing: root.gutterSpace

          Text {
            text: "clear_all"
            font.family: UserInterface.iconFont
            font.pixelSize: root.iconSize
            color: Theme.text
          }

          Text {
            text: root.viewingHistory ? "Clear history" : "Clear all"
            font.family: UserInterface.textFont
            font.pixelSize: root.labelFontSize
            font.weight: Font.DemiBold
            color: Theme.text
          }
        }
      }

      InteractiveSurface {
        id: historyBtn
        readonly property bool hasLeft: headerActions.showClear
        Layout.preferredWidth: root.actionSize
        Layout.preferredHeight: root.actionSize
        topLeftRadius: hasLeft ? UserInterface.innerRadius : UserInterface.baseRadius
        bottomLeftRadius: hasLeft ? UserInterface.innerRadius : UserInterface.baseRadius
        topRightRadius: UserInterface.innerRadius
        bottomRightRadius: UserInterface.innerRadius
        color: root.viewingHistory ? Theme.primary : Theme.surface
        hoverColor: root.viewingHistory ? Theme.primary : Theme.overlay
        rippleColor: root.viewingHistory ? Theme.background : Theme.primary
        pressedScale: 0.92
        onClicked: root.viewingHistory = !root.viewingHistory

        Behavior on topLeftRadius {
          NumberAnimation {
            duration: Motion.durationShort
            easing.type: Easing.Bezier
            easing.bezierCurve: Motion.expressiveEffects
          }
        }

        Behavior on bottomLeftRadius {
          NumberAnimation {
            duration: Motion.durationShort
            easing.type: Easing.Bezier
            easing.bezierCurve: Motion.expressiveEffects
          }
        }

        Text {
          anchors.centerIn: parent
          text: "history"
          font.family: UserInterface.iconFont
          font.pixelSize: root.iconSize
          color: root.viewingHistory ? Theme.background : Theme.text
        }
      }

      InteractiveSurface {
        id: dndBtn
        Layout.preferredWidth: root.actionSize
        Layout.preferredHeight: root.actionSize
        topLeftRadius: UserInterface.innerRadius
        bottomLeftRadius: UserInterface.innerRadius
        topRightRadius: UserInterface.baseRadius
        bottomRightRadius: UserInterface.baseRadius
        color: NotificationService.doNotDisturb ? Theme.primary : Theme.surface
        hoverColor: NotificationService.doNotDisturb ? Theme.primary : Theme.overlay
        rippleColor: NotificationService.doNotDisturb ? Theme.background : Theme.primary
        pressedScale: 0.92
        onClicked: NotificationService.toggleDoNotDisturb()

        Item {
          anchors.centerIn: parent
          width: root.iconSize
          height: root.iconSize

          property real activeProgress: NotificationService.doNotDisturb ? 1.0 : 0.0

          Behavior on activeProgress {
            NumberAnimation {
              duration: Motion.durationShort
              easing.type: Easing.Bezier
              easing.bezierCurve: Motion.expressiveSpatial
            }
          }

          Text {
            anchors.centerIn: parent
            text: "notifications_active"
            font.family: UserInterface.iconFont
            font.pixelSize: root.iconSize
            color: Theme.text
            opacity: 1.0 - parent.activeProgress
            scale: 1.0 - (0.2 * parent.activeProgress)
            rotation: -18 * parent.activeProgress
          }

          Text {
            anchors.centerIn: parent
            text: "notifications_off"
            font.family: UserInterface.iconFont
            font.pixelSize: root.iconSize
            color: Theme.background
            opacity: parent.activeProgress
            scale: 0.8 + (0.2 * parent.activeProgress)
            rotation: 18 * (1.0 - parent.activeProgress)
          }
        }
      }
    }
  }

  Item {
    id: contentArea
    Layout.fillWidth: true
    Layout.fillHeight: true
    Layout.leftMargin: root.layoutSpace
    Layout.rightMargin: root.layoutSpace
    Layout.bottomMargin: root.layoutSpace
    clip: true

    Item {
      id: historyPage
      anchors.fill: parent
      visible: opacity > 0.01
      opacity: root.viewProgress
      transform: Translate {
        x: root.viewShiftPx * (1.0 - root.viewProgress)
      }

      Rectangle {
        id: historySearchBar
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: UserInterface.size(root.winW, root.winH, "headlineSmall")
        radius: UserInterface.baseRadius
        color: Theme.surface
        visible: opacity > 0.01
        opacity: NotificationService.isHistoryEmpty ? 0.0 : 1.0

        Behavior on opacity {
          NumberAnimation {
            duration: Motion.durationShort
            easing.type: Easing.Bezier
            easing.bezierCurve: Motion.expressiveEffects
          }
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
            text: NotificationService.historySearchQuery
            onTextEdited: NotificationService.historySearchQuery = text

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
            visible: NotificationService.historySearchQuery.length > 0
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
              NotificationService.clearHistorySearch();
              historySearchInput.forceActiveFocus();
            }
          }
        }
      }

      Item {
        id: historyEmptyState
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: NotificationService.isHistoryEmpty ? parent.top : historySearchBar.bottom
        anchors.bottom: parent.bottom
        visible: opacity > 0.01
        opacity: (NotificationService.isHistoryEmpty || NotificationService.filteredHistoryItems.length === 0) ? 1.0 : 0.0

        Behavior on opacity {
          NumberAnimation {
            duration: Motion.durationShort
            easing.type: Easing.Bezier
            easing.bezierCurve: Motion.expressiveEffects
          }
        }

        ColumnLayout {
          anchors.centerIn: parent
          spacing: root.sectionSpace

          Text {
            Layout.alignment: Qt.AlignHCenter
            text: NotificationService.isHistoryEmpty ? "history" : "search_off"
            font.family: UserInterface.iconFont
            font.pixelSize: root.emptyIconSize
            color: Theme.muted
          }

          Text {
            Layout.alignment: Qt.AlignHCenter
            text: NotificationService.isHistoryEmpty ? "No history yet" : "No matches"
            font.family: UserInterface.textFont
            font.pixelSize: root.headerFontSize
            font.weight: Font.DemiBold
            color: Theme.text
          }

          Text {
            Layout.alignment: Qt.AlignHCenter
            text: NotificationService.isHistoryEmpty ? "Dismissed notifications will appear here" : "Try a different search term"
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
        opacity: (!NotificationService.isHistoryEmpty && NotificationService.filteredHistoryItems.length > 0) ? 1.0 : 0.0
        model: NotificationService.filteredHistoryItems
        spacing: root.sectionSpace

        Behavior on opacity {
          NumberAnimation {
            duration: Motion.durationShort
            easing.type: Easing.Bezier
            easing.bezierCurve: Motion.expressiveEffects
          }
        }

        displaced: Transition {
          NumberAnimation {
            properties: "x,y"
            duration: Motion.durationShort
            easing.type: Easing.Bezier
            easing.bezierCurve: Motion.expressiveSpatial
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
        readonly property bool hasExpandableBody: body.length > 0 && historyBodyMeasure.truncated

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
          spacing: Math.max(2, Math.round(root.gutterSpace * 0.5))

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
            }

            Text {
              text: NotificationService.relativeTimeFromMs(historyCard.modelData ? historyCard.modelData.receivedAt : 0)
              font.family: UserInterface.textFont
              font.pixelSize: root.labelFontSize
              color: Theme.muted
              verticalAlignment: Text.AlignVCenter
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
              onClicked: NotificationService.removeHistoryItem(historyCard.index)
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

            Behavior on Layout.preferredHeight {
              NumberAnimation {
                duration: Motion.durationMedium
                easing.type: Easing.Bezier
                easing.bezierCurve: Motion.expressiveSpatial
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
              onClicked: historyCard.expanded = !historyCard.expanded
            }
          }

          Text {
            visible: historyCard.hasExpandableBody
            Layout.topMargin: Math.max(2, Math.round(root.gutterSpace * 0.5))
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
              onClicked: historyCard.expanded = !historyCard.expanded
            }
          }
        }
      }
    }
    }

    Item {
      id: notificationsPage
      anchors.fill: parent
      visible: opacity > 0.01
      opacity: 1.0 - root.viewProgress
      transform: Translate {
        x: -root.viewShiftPx * root.viewProgress
      }

      Item {
        id: notificationsEmptyState
        anchors.fill: parent
        visible: opacity > 0.01
        opacity: NotificationService.isEmpty ? 1.0 : 0.0

        property real dndProgress: NotificationService.doNotDisturb ? 1.0 : 0.0

        Behavior on dndProgress {
          NumberAnimation {
            duration: Motion.durationShort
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

        ColumnLayout {
          anchors.centerIn: parent
          spacing: root.sectionSpace

          Item {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: root.emptyIconSize
            Layout.preferredHeight: root.emptyIconSize

            Text {
              anchors.centerIn: parent
              text: "notifications_none"
              font.family: UserInterface.iconFont
              font.pixelSize: root.emptyIconSize
              color: Theme.muted
              opacity: 1.0 - notificationsEmptyState.dndProgress
              scale: 1.0 - (0.15 * notificationsEmptyState.dndProgress)
              rotation: -18 * notificationsEmptyState.dndProgress
            }

            Text {
              anchors.centerIn: parent
              text: "notifications_off"
              font.family: UserInterface.iconFont
              font.pixelSize: root.emptyIconSize
              color: Theme.primary
              opacity: notificationsEmptyState.dndProgress
              scale: 0.85 + (0.15 * notificationsEmptyState.dndProgress)
              rotation: 18 * (1.0 - notificationsEmptyState.dndProgress)
            }
          }

          Item {
            id: emptyTitleSlot
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: Math.max(caughtUpTitle.implicitWidth, dndOnTitle.implicitWidth)
            Layout.preferredHeight: Math.max(caughtUpTitle.implicitHeight, dndOnTitle.implicitHeight)

            Text {
              id: caughtUpTitle
              anchors.centerIn: parent
              text: "All caught up"
              font.family: UserInterface.textFont
              font.pixelSize: root.headerFontSize
              font.weight: Font.DemiBold
              color: Theme.text
              opacity: 1.0 - notificationsEmptyState.dndProgress
              scale: 1.0 - (0.06 * notificationsEmptyState.dndProgress)
            }

            Text {
              id: dndOnTitle
              anchors.centerIn: parent
              text: "Do Not Disturb is on"
              font.family: UserInterface.textFont
              font.pixelSize: root.headerFontSize
              font.weight: Font.DemiBold
              color: Theme.text
              opacity: notificationsEmptyState.dndProgress
              scale: 0.94 + (0.06 * notificationsEmptyState.dndProgress)
            }
          }

          Text {
            Layout.alignment: Qt.AlignHCenter
            text: "No new notifications"
            font.family: UserInterface.textFont
            font.pixelSize: root.labelFontSize
            color: Theme.muted
          }
        }
      }

      ListView {
        id: groupList
        anchors.fill: parent
        clip: true
        visible: opacity > 0.01

        model: NotificationService.notificationGroups
        spacing: root.sectionSpace

        displaced: Transition {
          NumberAnimation {
            properties: "x,y"
            duration: Motion.durationShort
            easing.type: Easing.Bezier
            easing.bezierCurve: Motion.expressiveSpatial
          }
        }

        SmoothScroll {
          id: groupScroll
        }

        opacity: (!NotificationService.isEmpty && !NotificationService.clearingAll) ? 1.0 : 0.0

        Behavior on opacity {
          NumberAnimation {
            duration: Motion.durationShort
            easing.type: Easing.Bezier
            easing.bezierCurve: Motion.expressiveEffects
          }
        }

    delegate: Rectangle {
      id: centerGroupCard
      required property var modelData

      property bool shellReady: false

      readonly property var items: modelData && modelData.notifications ? modelData.notifications : []
      readonly property string appName: modelData ? modelData.appName : ""
      readonly property string appIcon: modelData ? modelData.appIcon : ""
      readonly property bool collapsed: modelData ? NotificationService.isAppCollapsed(modelData.appName) : false
      readonly property int remainingCount: NotificationService.centerRemainingCount(items)
      readonly property bool hasCritical: items.some(n => NotificationService.isCritical(n))
      readonly property bool cardDismissing: NotificationService.isCenterGroupDismissing(items)
      readonly property int headerHeight: UserInterface.size(root.winW, root.winH, "headlineSmall")
      readonly property int iconBoxSize: UserInterface.size(root.winW, root.winH, "bodyLarge")
      readonly property int actionHeight: UserInterface.size(root.winW, root.winH, "titleMedium")
      readonly property int titleFontSize: UserInterface.size(root.winW, root.winH, "bodyCompact")
      readonly property int bodyFontSize: UserInterface.size(root.winW, root.winH, "labelMedium")

      Component.onCompleted: Qt.callLater(() => {
        shellReady = true;
      })

      width: groupList.width
      implicitHeight: cardDismissing ? 0 : cardContent.implicitHeight
      opacity: cardDismissing ? 0.0 : 1.0
      scale: cardDismissing ? 0.96 : 1.0
      transformOrigin: Item.Top
      radius: UserInterface.baseRadius
      color: Theme.surface
      clip: true

      Behavior on implicitHeight {
        enabled: centerGroupCard.shellReady && centerGroupCard.cardDismissing
        NumberAnimation {
          duration: Motion.durationShort
          easing.type: Easing.Bezier
          easing.bezierCurve: Motion.expressiveSpatial
        }
      }

      Behavior on scale {
        NumberAnimation {
          duration: Motion.durationShort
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

      ColumnLayout {
        id: cardContent
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: 0

        Item {
          Layout.fillWidth: true
          Layout.preferredHeight: centerGroupCard.headerHeight

          InteractiveSurface {
            id: headerSurface
            anchors.fill: parent
            radius: UserInterface.baseRadius
            color: "transparent"
          hoverColor: Theme.overlay
          rippleColor: Theme.primary
          pressedScale: 1.0
          acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
          onClicked: mouse => {
            if (mouse.button === Qt.RightButton || mouse.button === Qt.MiddleButton) {
              NotificationService.requestCenterGroupDismiss(centerGroupCard.items, Motion.durationShort);
            } else if (centerGroupCard.appName.length > 0) {
              NotificationService.toggleApp(centerGroupCard.appName);
            }
          }

          RowLayout {
            anchors.fill: parent
            anchors.leftMargin: root.sectionSpace
            anchors.rightMargin: root.sectionSpace
            spacing: root.sectionSpace

            Item {
              Layout.preferredWidth: centerGroupCard.iconBoxSize
              Layout.preferredHeight: centerGroupCard.iconBoxSize
              Layout.alignment: Qt.AlignVCenter

              Image {
                id: appIconImg
                anchors.centerIn: parent
                width: centerGroupCard.iconBoxSize
                height: centerGroupCard.iconBoxSize
                source: NotificationService.iconSourceFor(centerGroupCard.appIcon)
                sourceSize: Qt.size(centerGroupCard.iconBoxSize * 2, centerGroupCard.iconBoxSize * 2)
                smooth: true
                mipmap: true
                visible: !centerGroupCard.hasCritical && !NotificationService.isNiri(centerGroupCard.appName) && status === Image.Ready
              }

              Text {
                anchors.centerIn: parent
                visible: centerGroupCard.hasCritical || NotificationService.isNiri(centerGroupCard.appName) || appIconImg.status !== Image.Ready
                text: centerGroupCard.hasCritical ? "priority_high" : NotificationService.fallbackIconForApp(centerGroupCard.appName)
                font.family: UserInterface.iconFont
                font.pixelSize: centerGroupCard.iconBoxSize
                color: centerGroupCard.hasCritical ? Theme.error : Theme.text
              }
            }

            Text {
              text: centerGroupCard.appName
              font.family: UserInterface.textFont
              font.pixelSize: centerGroupCard.titleFontSize
              font.weight: Font.DemiBold
              color: centerGroupCard.hasCritical ? Theme.error : Theme.text
              elide: Text.ElideRight
              verticalAlignment: Text.AlignVCenter
              Layout.fillWidth: true
              Layout.alignment: Qt.AlignVCenter
            }

            Rectangle {
              visible: centerGroupCard.remainingCount > 0
              Layout.preferredHeight: UserInterface.size(root.winW, root.winH, "bodyWide")
              Layout.preferredWidth: UserInterface.size(root.winW, root.winH, "bodyWide")
              Layout.alignment: Qt.AlignVCenter
              radius: UserInterface.baseRadius
              color: Theme.overlay

              Text {
                id: countText
                anchors.centerIn: parent
                text: centerGroupCard.remainingCount
                font.family: UserInterface.textFont
                font.pixelSize: root.labelFontSize
                font.weight: Font.Bold
                color: centerGroupCard.hasCritical ? Theme.error : Theme.info
              }
            }

              Item {
                Layout.preferredWidth: centerGroupCard.actionHeight
                Layout.preferredHeight: centerGroupCard.actionHeight
              }

              Text {
                id: groupExpandChevron
                text: "expand_more"
                font.family: UserInterface.iconFont
                font.pixelSize: centerGroupCard.iconBoxSize
                color: Theme.muted
                rotation: centerGroupCard.collapsed ? 0 : 180
                Layout.alignment: Qt.AlignVCenter

                Behavior on rotation {
                  NumberAnimation {
                    duration: Motion.durationShort
                    easing.type: Easing.Bezier
                    easing.bezierCurve: Motion.expressiveSpatial
                  }
                }
              }
            }
          }

          IconButton {
            z: 2
            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right
            anchors.rightMargin: root.sectionSpace + groupExpandChevron.implicitWidth + root.sectionSpace
            enabled: !centerGroupCard.cardDismissing
            winW: root.winW
            winH: root.winH
            icon: "clear_all"
            buttonSize: centerGroupCard.actionHeight
            iconSize: centerGroupCard.iconBoxSize
            backgroundColor: "transparent"
            iconColor: Theme.muted
            hoverIconColor: Theme.text
            onClicked: NotificationService.requestCenterGroupDismiss(centerGroupCard.items, Motion.durationShort)
          }
        }

        Item {
          id: groupBodyClip
          property real expandProgress: centerGroupCard.collapsed ? 0.0 : 1.0
          Layout.fillWidth: true
          Layout.preferredHeight: Math.round(groupBody.implicitHeight * expandProgress)
          opacity: expandProgress
          visible: expandProgress > 0.005
          clip: true

          Behavior on expandProgress {
            enabled: centerGroupCard.shellReady
            NumberAnimation {
              duration: Motion.durationShort
              easing.type: Easing.Bezier
              easing.bezierCurve: Motion.expressiveSpatial
            }
          }

          ColumnLayout {
            id: groupBody
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            spacing: 0

          Repeater {
            model: centerGroupCard.items

            Item {
              id: notifRow
              required property var modelData
              required property int index

              readonly property int notifId: modelData ? modelData.id : -1
              readonly property bool rowDismissing: NotificationService.isCenterRowDismissing(notifId)
              readonly property bool rowCritical: NotificationService.isCritical(modelData)
              readonly property string bodyText: modelData && modelData.body ? modelData.body : ""
              readonly property string avatarSource: NotificationService.avatarImageSource(modelData)
              readonly property bool messageExpanded: NotificationService.isNotifExpanded(notifId)
              readonly property bool hasExpandableBody: bodyText.length > 0 && bodyMeasure.truncated

              Layout.fillWidth: true
              implicitHeight: rowDismissing ? 0 : (rowBody.implicitHeight + root.sectionSpace * 2)
              opacity: rowDismissing ? 0.0 : 1.0
              clip: true

              Behavior on implicitHeight {
                enabled: notifRow.rowDismissing
                NumberAnimation {
                  duration: Motion.durationShort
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

              Rectangle {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: root.layoutSpace
                anchors.rightMargin: root.layoutSpace
                height: 1
                color: Theme.overlay
                opacity: notifRow.index === 0 ? 0.85 : 0.55
              }

              ColumnLayout {
                id: rowBody
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.leftMargin: root.layoutSpace
                anchors.rightMargin: root.layoutSpace
                anchors.topMargin: root.sectionSpace
                spacing: root.gutterSpace

                RowLayout {
                  Layout.fillWidth: true
                  Layout.alignment: Qt.AlignTop
                  spacing: root.sectionSpace

                  ClippingRectangle {
                    id: avatarFrame
                    visible: notifRow.avatarSource.length > 0 && avatarImg.status === Image.Ready
                    Layout.preferredWidth: centerGroupCard.actionHeight
                    Layout.preferredHeight: centerGroupCard.actionHeight
                    Layout.alignment: Qt.AlignVCenter
                    radius: Math.round(centerGroupCard.actionHeight / 2)
                    color: Theme.overlay

                    Image {
                      id: avatarImg
                      anchors.fill: parent
                      source: notifRow.avatarSource
                      sourceSize: Qt.size(Math.max(1, width * 2), Math.max(1, height * 2))
                      fillMode: Image.PreserveAspectCrop
                      asynchronous: true
                      cache: true
                      smooth: true
                      mipmap: true
                    }
                  }

                  ColumnLayout {
                    Layout.preferredWidth: 0
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignTop
                    spacing: Math.max(2, Math.round(root.gutterSpace * 0.5))

                    RowLayout {
                      Layout.fillWidth: true
                      Layout.preferredHeight: centerGroupCard.actionHeight
                      spacing: root.gutterSpace

                      Text {
                        visible: notifRow.modelData && notifRow.modelData.summary.length > 0
                        text: notifRow.modelData ? notifRow.modelData.summary : ""
                        textFormat: Text.PlainText
                        font.family: UserInterface.textFont
                        font.pixelSize: centerGroupCard.titleFontSize
                        font.weight: Font.Medium
                        color: notifRow.rowCritical ? Theme.error : Theme.text
                        maximumLineCount: 1
                        elide: Text.ElideRight
                        verticalAlignment: Text.AlignVCenter
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter
                      }

                      Text {
                        text: NotificationService.relativeTime(notifRow.modelData)
                        font.family: UserInterface.textFont
                        font.pixelSize: root.labelFontSize
                        color: Theme.muted
                        verticalAlignment: Text.AlignVCenter
                        Layout.alignment: Qt.AlignVCenter
                        Layout.rightMargin: root.gutterSpace
                      }

                      IconButton {
                        Layout.preferredWidth: centerGroupCard.actionHeight
                        Layout.preferredHeight: centerGroupCard.actionHeight
                        Layout.alignment: Qt.AlignVCenter
                        enabled: !notifRow.rowDismissing && !centerGroupCard.cardDismissing
                        winW: root.winW
                        winH: root.winH
                        icon: "close"
                        buttonSize: centerGroupCard.actionHeight
                        iconSize: centerGroupCard.iconBoxSize
                        backgroundColor: "transparent"
                        iconColor: Theme.muted
                        hoverIconColor: Theme.text
                        onClicked: NotificationService.requestCenterDismiss(notifRow.modelData, Motion.durationShort)
                      }
                    }

                    Item {
                      id: bodyClip
                      visible: notifRow.bodyText.length > 0
                      Layout.fillWidth: true
                      Layout.rightMargin: centerGroupCard.actionHeight + root.gutterSpace
                      Layout.topMargin: -Math.max(0, Math.round((centerGroupCard.actionHeight - centerGroupCard.titleFontSize) / 2) - root.gutterSpace)
                      Layout.preferredHeight: notifRow.messageExpanded ? bodyLabel.implicitHeight : Math.min(bodyLabel.implicitHeight, bodyMeasure.implicitHeight)
                      clip: true

                      Behavior on Layout.preferredHeight {
                        enabled: centerGroupCard.shellReady
                        NumberAnimation {
                          duration: Motion.durationMedium
                          easing.type: Easing.Bezier
                          easing.bezierCurve: Motion.expressiveSpatial
                        }
                      }

                      Text {
                        id: bodyMeasure
                        visible: false
                        width: parent.width
                        text: notifRow.bodyText
                        textFormat: Text.PlainText
                        font.family: UserInterface.textFont
                        font.pixelSize: centerGroupCard.bodyFontSize
                        wrapMode: Text.WordWrap
                        maximumLineCount: 3
                        elide: Text.ElideRight
                      }

                      Text {
                        id: bodyLabel
                        width: parent.width
                        text: notifRow.bodyText
                        textFormat: Text.PlainText
                        font.family: UserInterface.textFont
                        font.pixelSize: centerGroupCard.bodyFontSize
                        color: Theme.muted
                        wrapMode: Text.WordWrap
                      }

                      MouseArea {
                        anchors.fill: parent
                        enabled: notifRow.hasExpandableBody
                        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: NotificationService.toggleNotifExpanded(notifRow.notifId)
                      }
                    }

                    Text {
                      visible: notifRow.hasExpandableBody
                      Layout.topMargin: Math.max(2, Math.round(root.gutterSpace * 0.5))
                      text: notifRow.messageExpanded ? "Show less" : "Show more"
                      font.family: UserInterface.textFont
                      font.pixelSize: root.labelFontSize
                      font.weight: Font.Medium
                      color: showMoreMouse.containsMouse ? Theme.text : Theme.primary

                      MouseArea {
                        id: showMoreMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: NotificationService.toggleNotifExpanded(notifRow.notifId)
                      }
                    }
                  }
                }

                RowLayout {
                  id: centerActionsRow
                  readonly property var visibleActions: NotificationService.visibleActions(notifRow.modelData)
                  visible: visibleActions.length > 0
                  Layout.fillWidth: true
                  Layout.topMargin: root.sectionSpace
                  spacing: visibleActions.length >= 2 ? root.gutterSpace : root.sectionSpace

                  Repeater {
                    model: centerActionsRow.visibleActions

                    InteractiveSurface {
                      id: centerActionBtn
                      required property var modelData
                      required property int index
                      readonly property bool isGrouped: centerActionsRow.visibleActions.length >= 2
                      readonly property bool isFirst: index === 0
                      readonly property bool isLast: index === centerActionsRow.visibleActions.length - 1
                      Layout.fillWidth: isGrouped
                      Layout.preferredWidth: isGrouped ? 1 : (actionLabel.implicitWidth + root.sectionSpace * 2)
                      Layout.preferredHeight: centerGroupCard.actionHeight
                      topLeftRadius: isGrouped ? (isFirst ? UserInterface.baseRadius : UserInterface.innerRadius) : UserInterface.baseRadius
                      bottomLeftRadius: isGrouped ? (isFirst ? UserInterface.baseRadius : UserInterface.innerRadius) : UserInterface.baseRadius
                      topRightRadius: isGrouped ? (isLast ? UserInterface.baseRadius : UserInterface.innerRadius) : UserInterface.baseRadius
                      bottomRightRadius: isGrouped ? (isLast ? UserInterface.baseRadius : UserInterface.innerRadius) : UserInterface.baseRadius
                      color: Theme.overlay
                      hoverColor: Theme.subtle
                      rippleColor: Theme.primary
                      interactive: !notifRow.rowDismissing && !centerGroupCard.cardDismissing
                      onClicked: NotificationService.invokeAction(notifRow.modelData, modelData, false)

                      Text {
                        id: actionLabel
                        anchors.centerIn: parent
                        width: centerActionBtn.isGrouped ? Math.max(0, parent.width - root.sectionSpace * 2) : implicitWidth
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                        text: modelData.text
                        font.family: UserInterface.textFont
                        font.pixelSize: root.labelFontSize
                        font.weight: Font.Medium
                        color: Theme.text
                      }
                    }
                  }

                  Item {
                    visible: centerActionsRow.visibleActions.length === 1
                    Layout.fillWidth: true
                  }
                }
              }
            }
          }
          }
        }
      }
    }
    }
  }
  }
}
