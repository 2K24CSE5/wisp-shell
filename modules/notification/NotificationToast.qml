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
  property var singleGroup: null

  readonly property int layoutSpace: UserInterface.space(winW, winH, "layout")
  readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property int gutterSpace: UserInterface.space(winW, winH, "gutter")
  readonly property int iconBoxSize: UserInterface.size(winW, winH, "bodyLarge")
  readonly property int actionHeight: UserInterface.size(winW, winH, "titleMedium")
  readonly property int iconFontSize: UserInterface.size(winW, winH, "bodyLarge")
  readonly property int titleFontSize: UserInterface.size(winW, winH, "bodyCompact")
  readonly property int bodyFontSize: UserInterface.size(winW, winH, "labelMedium")
  readonly property int metaFontSize: UserInterface.size(winW, winH, "labelMedium")

  spacing: sectionSpace

  Repeater {
    model: root.singleGroup ? [root.singleGroup] : NotificationService.toastGroups

    Item {
      id: toastGroupItem
      required property var modelData
      property bool shellReady: false

      readonly property var items: modelData && modelData.notifications ? modelData.notifications : []
      readonly property string appName: modelData ? modelData.appName : ""
      readonly property string appIcon: modelData ? modelData.appIcon : ""
      readonly property bool cardDismissing: NotificationService.isToastGroupDismissing(appName, items)

      Component.onCompleted: Qt.callLater(() => {
        shellReady = true;
      })

      Layout.fillWidth: true
      Layout.alignment: Qt.AlignTop
      implicitHeight: cardDismissing ? 0 : toastShell.height
      opacity: cardDismissing ? 0.0 : 1.0
      clip: cardDismissing

      Behavior on implicitHeight {
        enabled: !Config.blurEnabled && toastGroupItem.shellReady && toastGroupItem.cardDismissing
        SpatialAnimation {}
      }

      Behavior on opacity {
        enabled: !Config.blurEnabled && toastGroupItem.cardDismissing
        EffectAnimation {}
      }

      Rectangle {
        id: toastShell
        x: 0
        width: parent.width
        anchors.top: parent.top
        implicitHeight: toastColumn.implicitHeight
        height: toastColumn.implicitHeight
        radius: UserInterface.baseRadius
        color: "transparent"
        clip: true
        opacity: cardDragHandler.active ? Math.max(0.35, 1.0 - Math.abs(x) / Math.max(1, width * 0.65)) : 1.0

        readonly property bool isHovered: toastHoverHandler.hovered

        Behavior on x {
          enabled: !cardDragHandler.active
          SpatialAnimation {}
        }

        HoverHandler {
          id: toastHoverHandler
          onHoveredChanged: NotificationService.setToastGroupHovered(toastGroupItem.items, hovered)
        }

        DragHandler {
          id: cardDragHandler
          target: toastShell
          yAxis.enabled: false
          xAxis.enabled: !toastGroupItem.cardDismissing
          onActiveChanged: {
            if (!active) {
              if (Math.abs(toastShell.x) > toastShell.width * 0.35) {
                NotificationService.requestToastGroupClose(toastGroupItem.appName, toastGroupItem.items, Motion.durationShort);
              } else {
                toastShell.x = 0;
              }
            }
          }
        }

        ColumnLayout {
          id: toastColumn
          anchors.left: parent.left
          anchors.right: parent.right
          anchors.top: parent.top
          spacing: 0

          Repeater {
            model: toastGroupItem.items

            Item {
              id: toastItem
              required property var modelData
              required property int index

              readonly property int notifId: modelData ? modelData.id : -1
              property bool entered: NotificationService.isSeen(notifId)

              readonly property bool rowDismissing: NotificationService.isToastRowDismissing(notifId)
              readonly property bool rowCritical: NotificationService.isCritical(modelData)
              readonly property string summaryText: modelData && modelData.summary ? modelData.summary.trim() : ""
              readonly property string bodyText: modelData && modelData.body ? modelData.body : ""
              readonly property string avatarSource: NotificationService.avatarImageSource(modelData)
              readonly property var previousBodies: NotificationService.previousBodiesFor(modelData)
              readonly property string displayMsg: bodyText.length > 0 ? bodyText : ""
              readonly property var actionsList: NotificationService.visibleActions(modelData)
              readonly property var defaultAct: NotificationService.defaultAction(modelData)
              readonly property bool messageExpanded: NotificationService.isNotifExpanded(notifId)
              readonly property bool hasExpandableMessage: displayMsg.length > 0 && (messageMeasure.truncated || messageText.implicitHeight > messageMeasure.implicitHeight + 1)
              readonly property bool shouldHide: (!Config.blurEnabled && !entered) || rowDismissing || toastGroupItem.cardDismissing

              Component.onCompleted: {
                if (!entered) {
                  NotificationService.markSeen(notifId);
                  Qt.callLater(() => {
                    entered = true;
                  });
                }
              }

              Layout.fillWidth: true
              Layout.alignment: Qt.AlignTop
              implicitHeight: rowDismissing ? 0 : toastItemLayout.implicitHeight
              opacity: shouldHide ? 0.0 : 1.0
              scale: shouldHide ? 0.94 : 1.0
              transformOrigin: Item.TopRight
              clip: true

              Behavior on implicitHeight {
                enabled: !Config.blurEnabled && toastItem.rowDismissing
                SpatialAnimation {}
              }

              Behavior on opacity {
                enabled: !Config.blurEnabled
                EffectAnimation {}
              }

              Behavior on scale {
                enabled: !Config.blurEnabled
                SpatialAnimation {}
              }

              Rectangle {
                visible: toastItem.index > 0
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: root.layoutSpace
                anchors.rightMargin: root.layoutSpace
                height: 1
                color: Theme.overlayBackdrop
                opacity: 0.7
              }

              MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                cursorShape: toastItem.defaultAct ? Qt.PointingHandCursor : Qt.ArrowCursor
                enabled: !toastItem.rowDismissing && !toastGroupItem.cardDismissing
                onClicked: mouse => {
                  if (mouse.button === Qt.RightButton) {
                    NotificationService.requestToastClose(toastGroupItem.appName, toastGroupItem.items, toastItem.modelData, Motion.durationShort);
                  } else if (mouse.button === Qt.MiddleButton) {
                    NotificationService.requestToastGroupClose(toastGroupItem.appName, toastGroupItem.items, Motion.durationShort);
                  } else if (mouse.button === Qt.LeftButton && toastItem.defaultAct) {
                    NotificationService.invokeAction(toastItem.modelData, toastItem.defaultAct, true);
                  }
                }
              }

              ColumnLayout {
                id: toastItemLayout
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                spacing: 0

                ColumnLayout {
                  Layout.fillWidth: true
                  Layout.alignment: Qt.AlignTop
                  Layout.leftMargin: root.layoutSpace
                  Layout.rightMargin: root.layoutSpace
                  Layout.topMargin: root.layoutSpace
                  Layout.bottomMargin: toastItem.actionsList.length > 0 ? root.sectionSpace : root.layoutSpace
                  spacing: root.gutterSpace

                  RowLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: root.actionHeight
                    spacing: root.sectionSpace

                    AppIcon {
                      Layout.preferredWidth: root.iconBoxSize
                      Layout.preferredHeight: root.iconBoxSize
                      Layout.alignment: Qt.AlignVCenter
                      winW: root.winW
                      winH: root.winH
                      size: root.iconFontSize
                      source: NotificationService.iconSourceFor(toastGroupItem.appIcon)
                      forceFallback: NotificationService.isNiri(toastGroupItem.appName) || toastItem.rowCritical
                      fallbackIcon: toastItem.rowCritical ? "priority_high" : (NotificationService.isNiri(toastGroupItem.appName) ? "local_fire_department" : "lightbulb")
                      fallbackColor: toastItem.rowCritical ? Theme.error : Theme.text
                    }

                    Text {
                      text: toastGroupItem.appName
                      textFormat: Text.PlainText
                      font.family: UserInterface.textFont
                      font.pixelSize: root.titleFontSize
                      font.weight: Font.DemiBold
                      color: toastItem.rowCritical ? Theme.error : Theme.text
                      verticalAlignment: Text.AlignVCenter
                      maximumLineCount: 1
                      elide: Text.ElideRight
                      Layout.fillWidth: true
                      Layout.alignment: Qt.AlignVCenter
                    }

                    IconButton {
                      Layout.preferredWidth: root.actionHeight
                      Layout.preferredHeight: root.actionHeight
                      Layout.alignment: Qt.AlignVCenter
                      enabled: !toastItem.rowDismissing && !toastGroupItem.cardDismissing
                      winW: root.winW
                      winH: root.winH
                      icon: "close"
                      buttonSize: root.actionHeight
                      iconSize: root.iconFontSize
                      backgroundColor: "transparent"
                      iconColor: Theme.muted
                      hoverIconColor: Theme.text
                      onClicked: NotificationService.requestToastClose(toastGroupItem.appName, toastGroupItem.items, toastItem.modelData, Motion.durationShort)
                    }
                  }

                  RowLayout {
                    Layout.fillWidth: true
                    spacing: root.sectionSpace

                    ClippingRectangle {
                      id: toastAvatarFrame
                      readonly property bool isNiriShot: NotificationService.isNiri(toastGroupItem.appName)
                      visible: toastItem.avatarSource.length > 0 && toastAvatarImg.status === Image.Ready
                      Layout.preferredWidth: isNiriShot ? Math.round(root.actionHeight * 1.6) : root.actionHeight
                      Layout.preferredHeight: root.actionHeight
                      Layout.alignment: Qt.AlignTop
                      radius: isNiriShot ? (UserInterface.innerRadius * 2) : Math.round(root.actionHeight / 2)
                      color: Theme.overlayBackdrop

                      Image {
                        id: toastAvatarImg
                        anchors.fill: parent
                        source: toastItem.avatarSource
                        sourceSize: Qt.size(root.actionHeight * 4, root.actionHeight * 4)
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
                      spacing: root.gutterSpace

                      Text {
                        visible: toastItem.summaryText.length > 0 && toastItem.summaryText.toLowerCase() !== toastGroupItem.appName.toLowerCase()
                        text: toastItem.summaryText
                        textFormat: Text.PlainText
                        font.family: UserInterface.textFont
                        font.pixelSize: root.titleFontSize
                        font.weight: Font.Medium
                        color: toastItem.rowCritical ? Theme.error : Theme.text
                        maximumLineCount: 1
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                        Layout.rightMargin: root.actionHeight + root.gutterSpace
                      }

                      Repeater {
                        model: toastItem.previousBodies

                        Text {
                          required property string modelData
                          Layout.fillWidth: true
                          Layout.rightMargin: root.actionHeight + root.gutterSpace
                          text: modelData
                          textFormat: Text.PlainText
                          font.family: UserInterface.textFont
                          font.pixelSize: root.bodyFontSize
                          color: Theme.muted
                          opacity: 0.78
                          wrapMode: Text.WordWrap
                        }
                      }

                      Item {
                        id: messageClip
                        property bool userToggled: false
                        visible: toastItem.displayMsg.length > 0
                        Layout.fillWidth: true
                        Layout.rightMargin: root.actionHeight + root.gutterSpace
                        Layout.alignment: Qt.AlignTop
                        Layout.preferredHeight: toastItem.messageExpanded ? messageText.implicitHeight : Math.min(messageText.implicitHeight, messageMeasure.implicitHeight)
                        clip: true

                        Behavior on Layout.preferredHeight {
                          enabled: toastItem.entered && messageClip.userToggled
                          SpatialAnimation {
                            duration: Motion.durationMedium
                          }
                        }

                        Text {
                          id: messageMeasure
                          visible: false
                          width: parent.width
                          text: toastItem.displayMsg
                          textFormat: Text.PlainText
                          font.family: UserInterface.textFont
                          font.pixelSize: root.bodyFontSize
                          font.weight: Font.Normal
                          wrapMode: Text.WordWrap
                          maximumLineCount: 2
                          elide: Text.ElideRight
                        }

                        Text {
                          id: messageText
                          width: parent.width
                          text: toastItem.displayMsg
                          textFormat: Text.PlainText
                          font.family: UserInterface.textFont
                          font.pixelSize: root.bodyFontSize
                          font.weight: Font.Normal
                          color: Theme.muted
                          wrapMode: Text.WordWrap
                        }

                        Ripple {
                          id: toastBodyRipple
                          visible: running
                          cornerRadius: UserInterface.innerRadius * 2
                          rippleColor: Theme.primary
                          maxOpacity: 0.08
                        }

                        MouseArea {
                          anchors.fill: parent
                          enabled: toastItem.hasExpandableMessage && !toastItem.rowDismissing && !toastGroupItem.cardDismissing
                          cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                          onPressed: mouse => toastBodyRipple.trigger(mouse.x, mouse.y)
                          onClicked: {
                            messageClip.userToggled = true;
                            NotificationService.toggleNotifExpanded(toastItem.notifId);
                          }
                        }
                      }

                      Text {
                        visible: toastItem.hasExpandableMessage
                        Layout.topMargin: root.gutterSpace
                        text: toastItem.messageExpanded ? "Show less" : "Show more"
                        font.family: UserInterface.textFont
                        font.pixelSize: root.metaFontSize
                        font.weight: Font.Medium
                        color: toastShowMoreMouse.containsMouse ? Theme.text : Theme.primary

                        MouseArea {
                          id: toastShowMoreMouse
                          anchors.fill: parent
                          hoverEnabled: true
                          enabled: !toastItem.rowDismissing && !toastGroupItem.cardDismissing
                          cursorShape: Qt.PointingHandCursor
                          onClicked: {
                            messageClip.userToggled = true;
                            NotificationService.toggleNotifExpanded(toastItem.notifId);
                          }
                        }
                      }
                    }
                  }
                }

                RowLayout {
                  visible: toastItem.actionsList.length > 0
                  Layout.fillWidth: true
                  Layout.alignment: Qt.AlignTop
                  Layout.leftMargin: root.layoutSpace + (toastAvatarFrame.visible ? (toastAvatarFrame.Layout.preferredWidth + root.sectionSpace) : 0)
                  Layout.rightMargin: root.layoutSpace
                  Layout.topMargin: 0
                  Layout.bottomMargin: root.layoutSpace
                  spacing: toastItem.actionsList.length >= 2 ? root.gutterSpace : root.sectionSpace

                  Repeater {
                    model: toastItem.actionsList

                    InteractiveSurface {
                      id: toastActionBtn
                      required property var modelData
                      required property int index
                      readonly property bool isGrouped: toastItem.actionsList.length >= 2
                      readonly property bool isFirst: index === 0
                      readonly property bool isLast: index === toastItem.actionsList.length - 1
                      Layout.fillWidth: isGrouped
                      Layout.preferredWidth: isGrouped ? 1 : (toastActionLabel.implicitWidth + root.sectionSpace * 2)
                      Layout.preferredHeight: root.actionHeight
                      topLeftRadius: isGrouped ? (isFirst ? UserInterface.baseRadius : UserInterface.innerRadius) : UserInterface.baseRadius
                      bottomLeftRadius: isGrouped ? (isFirst ? UserInterface.baseRadius : UserInterface.innerRadius) : UserInterface.baseRadius
                      topRightRadius: isGrouped ? (isLast ? UserInterface.baseRadius : UserInterface.innerRadius) : UserInterface.baseRadius
                      bottomRightRadius: isGrouped ? (isLast ? UserInterface.baseRadius : UserInterface.innerRadius) : UserInterface.baseRadius
                      color: Theme.surfaceBackdrop
                      hoverColor: Theme.subtleTint
                      rippleColor: toastActionBtn.hovered ? Theme.background : Theme.primary
                      interactive: !toastItem.rowDismissing && !toastGroupItem.cardDismissing
                      onClicked: NotificationService.invokeAction(toastItem.modelData, modelData, true)

                      Text {
                        id: toastActionLabel
                        anchors.centerIn: parent
                        width: toastActionBtn.isGrouped ? Math.max(0, parent.width - root.sectionSpace * 2) : implicitWidth
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                        text: modelData.text
                        font.family: UserInterface.textFont
                        font.pixelSize: root.metaFontSize
                        font.weight: Font.Medium
                        color: Theme.text
                      }
                    }
                  }

                  Item {
                    visible: toastItem.actionsList.length === 1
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
