pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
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

  property bool viewingHistory: NotificationService.viewingHistory
  property real viewProgress: viewingHistory ? 1.0 : 0.0
  readonly property int viewShiftPx: Math.max(8, Math.round(root.sectionSpace * 1.25))

  onViewingHistoryChanged: {
    if (NotificationService.viewingHistory !== viewingHistory)
      NotificationService.viewingHistory = viewingHistory;
  }

  Behavior on viewProgress {
    SpatialAnimation {
      duration: Motion.durationMedium
    }
  }

  spacing: sectionSpace

  Connections {
    target: NotificationService
    function onUnreadCountChanged(): void {
      if (NotificationService.isEmpty)
        groupScroll.stopMomentum();
    }
    function onViewingHistoryChanged(): void {
      if (root.viewingHistory !== NotificationService.viewingHistory)
        root.viewingHistory = NotificationService.viewingHistory;
    }
  }

  RowLayout {
    id: headerRow
    Layout.fillWidth: true
    Layout.fillHeight: false
    Layout.preferredHeight: root.actionSize
    Layout.maximumHeight: root.actionSize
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
      readonly property bool showClear: root.viewingHistory ? !NotificationHistoryService.isEmpty : (!NotificationService.isEmpty && !NotificationService.clearingAll)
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
            NotificationHistoryService.clear();
          else
            NotificationService.requestClearAll(Motion.durationShort);
        }

        Behavior on opacity {
          EffectAnimation {}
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
          EffectAnimation {}
        }

        Behavior on bottomLeftRadius {
          EffectAnimation {}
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
            SpatialAnimation {}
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

    NotificationHistoryPage {
      anchors.fill: parent
      winW: root.winW
      winH: root.winH
      visible: opacity > 0.01
      opacity: root.viewProgress
      transform: Translate {
        x: root.viewShiftPx * (1.0 - root.viewProgress)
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
          SpatialAnimation {}
        }

        Behavior on opacity {
          EffectAnimation {}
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
        verticalLayoutDirection: ListView.TopToBottom
        boundsBehavior: Flickable.StopAtBounds

        model: NotificationService.notificationGroups
        spacing: root.sectionSpace

        displaced: Transition {
          SpatialAnimation {
            properties: "x,y"
          }
        }

        SmoothScroll {
          id: groupScroll
        }

        opacity: (!NotificationService.isEmpty && !NotificationService.clearingAll) ? 1.0 : 0.0

        Behavior on opacity {
          EffectAnimation {}
        }

        delegate: NotificationGroupCard {
          width: groupList.width
          winW: root.winW
          winH: root.winH
        }
      }
    }
  }
}
