pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.configs
import qs.services
import qs.components

Rectangle {
  id: root

  required property var modelData
  property real winW: 0
  property real winH: 0

  readonly property int layoutSpace: UserInterface.space(winW, winH, "layout")
  readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property int gutterSpace: UserInterface.space(winW, winH, "gutter")
  readonly property int labelFontSize: UserInterface.size(winW, winH, "labelMedium")

  property bool shellReady: false

  readonly property var items: modelData && modelData.notifications ? modelData.notifications : []
  readonly property string appName: modelData ? modelData.appName : ""
  readonly property string appIcon: modelData ? modelData.appIcon : ""
  readonly property bool collapsed: modelData ? NotificationService.isAppCollapsed(modelData.appName) : false
  readonly property int remainingCount: NotificationService.centerRemainingCount(items)
  readonly property bool hasCritical: items.some(n => NotificationService.isCritical(n))
  readonly property bool cardDismissing: NotificationService.isCenterGroupDismissing(items)
  readonly property int headerHeight: UserInterface.size(winW, winH, "headlineSmall")
  readonly property int iconBoxSize: UserInterface.size(winW, winH, "bodyLarge")
  readonly property int actionHeight: UserInterface.size(winW, winH, "titleMedium")
  readonly property int titleFontSize: UserInterface.size(winW, winH, "bodyCompact")
  readonly property int bodyFontSize: UserInterface.size(winW, winH, "labelMedium")

  Component.onCompleted: Qt.callLater(() => {
    shellReady = true;
  })

  implicitHeight: cardDismissing ? 0 : cardContent.implicitHeight
  opacity: cardDismissing ? 0.0 : 1.0
  scale: cardDismissing ? 0.96 : 1.0
  transformOrigin: Item.Top
  radius: UserInterface.baseRadius
  color: Theme.surface
  clip: true

  Behavior on implicitHeight {
    enabled: root.shellReady && root.cardDismissing
    SpatialAnimation {}
  }

  Behavior on scale {
    SpatialAnimation {}
  }

  Behavior on opacity {
    EffectAnimation {}
  }

  ColumnLayout {
    id: cardContent
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.top: parent.top
    spacing: 0

    Item {
      Layout.fillWidth: true
      Layout.preferredHeight: root.headerHeight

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
            NotificationService.requestCenterGroupDismiss(root.items, Motion.durationShort);
          } else if (root.appName.length > 0) {
            NotificationService.toggleApp(root.appName);
          }
        }

        RowLayout {
          anchors.fill: parent
          anchors.leftMargin: root.sectionSpace
          anchors.rightMargin: root.sectionSpace
          spacing: root.sectionSpace

          Item {
            Layout.preferredWidth: root.iconBoxSize
            Layout.preferredHeight: root.iconBoxSize
            Layout.alignment: Qt.AlignVCenter

            Image {
              id: appIconImg
              anchors.centerIn: parent
              width: root.iconBoxSize
              height: root.iconBoxSize
              source: NotificationService.iconSourceFor(root.appIcon)
              sourceSize: Qt.size(root.iconBoxSize * 2, root.iconBoxSize * 2)
              smooth: true
              mipmap: true
              visible: !root.hasCritical && !NotificationService.isNiri(root.appName) && status === Image.Ready
            }

            Text {
              anchors.centerIn: parent
              visible: root.hasCritical || NotificationService.isNiri(root.appName) || appIconImg.status !== Image.Ready
              text: root.hasCritical ? "priority_high" : NotificationService.fallbackIconForApp(root.appName)
              font.family: UserInterface.iconFont
              font.pixelSize: root.iconBoxSize
              color: root.hasCritical ? Theme.error : Theme.text
            }
          }

          Text {
            text: root.appName
            font.family: UserInterface.textFont
            font.pixelSize: root.titleFontSize
            font.weight: Font.DemiBold
            color: root.hasCritical ? Theme.error : Theme.text
            elide: Text.ElideRight
            verticalAlignment: Text.AlignVCenter
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
          }

          Rectangle {
            visible: root.remainingCount > 0
            Layout.preferredHeight: UserInterface.size(root.winW, root.winH, "bodyWide")
            Layout.preferredWidth: UserInterface.size(root.winW, root.winH, "bodyWide")
            Layout.alignment: Qt.AlignVCenter
            radius: UserInterface.baseRadius
            color: Theme.overlay

            Text {
              anchors.centerIn: parent
              text: root.remainingCount
              font.family: UserInterface.textFont
              font.pixelSize: root.labelFontSize
              font.weight: Font.Bold
              color: root.hasCritical ? Theme.error : Theme.info
            }
          }

          Item {
            Layout.preferredWidth: root.actionHeight
            Layout.preferredHeight: root.actionHeight
          }

          Text {
            id: groupExpandChevron
            text: "expand_more"
            font.family: UserInterface.iconFont
            font.pixelSize: root.iconBoxSize
            color: Theme.muted
            rotation: root.collapsed ? 0 : 180
            Layout.alignment: Qt.AlignVCenter

            Behavior on rotation {
              SpatialAnimation {}
            }
          }
        }
      }

      IconButton {
        z: 2
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
        anchors.rightMargin: root.sectionSpace + groupExpandChevron.implicitWidth + root.sectionSpace
        enabled: !root.cardDismissing
        winW: root.winW
        winH: root.winH
        icon: "clear_all"
        buttonSize: root.actionHeight
        iconSize: root.iconBoxSize
        backgroundColor: "transparent"
        iconColor: Theme.muted
        hoverIconColor: Theme.text
        onClicked: NotificationService.requestCenterGroupDismiss(root.items, Motion.durationShort)
      }
    }

    Item {
      id: groupBodyClip
      property real expandProgress: root.collapsed ? 0.0 : 1.0
      Layout.fillWidth: true
      Layout.preferredHeight: Math.round(groupBody.implicitHeight * expandProgress)
      opacity: expandProgress
      visible: expandProgress > 0.005
      clip: true

      Behavior on expandProgress {
        enabled: root.shellReady
        SpatialAnimation {}
      }

      ColumnLayout {
        id: groupBody
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: 0

        Repeater {
          model: root.items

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
              SpatialAnimation {}
            }

            Behavior on opacity {
              EffectAnimation {}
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
                  Layout.preferredWidth: root.actionHeight
                  Layout.preferredHeight: root.actionHeight
                  Layout.alignment: Qt.AlignVCenter
                  radius: Math.round(root.actionHeight / 2)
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
                    Layout.preferredHeight: root.actionHeight
                    spacing: root.gutterSpace

                    Text {
                      visible: notifRow.modelData && notifRow.modelData.summary.length > 0
                      text: notifRow.modelData ? notifRow.modelData.summary : ""
                      textFormat: Text.PlainText
                      font.family: UserInterface.textFont
                      font.pixelSize: root.titleFontSize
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
                      Layout.preferredWidth: root.actionHeight
                      Layout.preferredHeight: root.actionHeight
                      Layout.alignment: Qt.AlignVCenter
                      enabled: !notifRow.rowDismissing && !root.cardDismissing
                      winW: root.winW
                      winH: root.winH
                      icon: "close"
                      buttonSize: root.actionHeight
                      iconSize: root.iconBoxSize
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
                    Layout.rightMargin: root.actionHeight + root.gutterSpace
                    Layout.topMargin: -Math.max(0, Math.round((root.actionHeight - root.titleFontSize) / 2) - root.gutterSpace)
                    Layout.preferredHeight: notifRow.messageExpanded ? bodyLabel.implicitHeight : Math.min(bodyLabel.implicitHeight, bodyMeasure.implicitHeight)
                    clip: true

                    readonly property bool messageExpanded: notifRow.messageExpanded
                    property bool userToggled: false
                    onMessageExpandedChanged: userToggled = true

                    Behavior on Layout.preferredHeight {
                      enabled: root.shellReady && bodyClip.userToggled
                      SpatialAnimation {
                        duration: Motion.durationMedium
                      }
                    }

                    Text {
                      id: bodyMeasure
                      visible: false
                      width: parent.width
                      text: notifRow.bodyText
                      textFormat: Text.PlainText
                      font.family: UserInterface.textFont
                      font.pixelSize: root.bodyFontSize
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
                      font.pixelSize: root.bodyFontSize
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
                    Layout.preferredHeight: root.actionHeight
                    topLeftRadius: isGrouped ? (isFirst ? UserInterface.baseRadius : UserInterface.innerRadius) : UserInterface.baseRadius
                    bottomLeftRadius: isGrouped ? (isFirst ? UserInterface.baseRadius : UserInterface.innerRadius) : UserInterface.baseRadius
                    topRightRadius: isGrouped ? (isLast ? UserInterface.baseRadius : UserInterface.innerRadius) : UserInterface.baseRadius
                    bottomRightRadius: isGrouped ? (isLast ? UserInterface.baseRadius : UserInterface.innerRadius) : UserInterface.baseRadius
                    color: Theme.overlay
                    hoverColor: Theme.subtle
                    rippleColor: Theme.primary
                    interactive: !notifRow.rowDismissing && !root.cardDismissing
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
