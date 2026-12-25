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

  spacing: sectionSpace

  Connections {
    target: NotificationService
    function onUnreadCountChanged(): void {
      if (NotificationService.isEmpty)
        groupScroll.stopMomentum();
    }
  }

  RowLayout {
    id: headerRow
    Layout.fillWidth: true
    Layout.topMargin: root.layoutSpace
    Layout.leftMargin: root.layoutSpace
    Layout.rightMargin: root.layoutSpace
    spacing: root.sectionSpace

    Text {
      text: "Notifications"
      font.family: UserInterface.textFont
      font.pixelSize: root.headerFontSize
      font.weight: Font.Bold
      color: Theme.text
      verticalAlignment: Text.AlignVCenter
      Layout.fillWidth: true
      Layout.alignment: Qt.AlignVCenter
    }

    Rectangle {
      Layout.preferredWidth: root.actionSize
      Layout.preferredHeight: root.actionSize
      Layout.alignment: Qt.AlignVCenter
      radius: UserInterface.baseRadius
      color: NotificationService.doNotDisturb ? Theme.primary : Theme.surface
      scale: dndMouse.pressed ? 0.92 : 1.0

      Behavior on scale {
        NumberAnimation {
          duration: Motion.durationMicro
          easing.type: Easing.Bezier
          easing.bezierCurve: Motion.expressiveSpatial
        }
      }

      HoverPlate {
        radius: parent.radius
        surfaceColor: Theme.overlay
        hovered: dndMouse.containsMouse && !NotificationService.doNotDisturb
        pressed: dndMouse.pressed && !NotificationService.doNotDisturb
        pressedScale: 1.0
      }

      Text {
        anchors.centerIn: parent
        text: NotificationService.doNotDisturb ? "notifications_off" : "notifications_active"
        font.family: UserInterface.iconFont
        font.pixelSize: root.iconSize
        color: NotificationService.doNotDisturb ? Theme.background : Theme.text
      }

      Ripple {
        id: dndRipple
        cornerRadius: parent.radius
        rippleColor: NotificationService.doNotDisturb ? Theme.background : Theme.primary
      }

      MouseArea {
        id: dndMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPressed: mouse => dndRipple.trigger(mouse.x, mouse.y)
        onClicked: NotificationService.toggleDoNotDisturb()
      }
    }

    Rectangle {
      visible: !NotificationService.isEmpty && !NotificationService.clearingAll
      implicitWidth: clearRow.implicitWidth + root.sectionSpace * 2
      Layout.preferredHeight: root.actionSize
      radius: UserInterface.baseRadius
      color: Theme.surface
      scale: clearMouse.pressed ? 0.94 : 1.0

      Behavior on scale {
        NumberAnimation {
          duration: Motion.durationMicro
          easing.type: Easing.Bezier
          easing.bezierCurve: Motion.expressiveSpatial
        }
      }

      HoverPlate {
        radius: parent.radius
        surfaceColor: Theme.overlay
        hovered: clearMouse.containsMouse
        pressed: clearMouse.pressed
        pressedScale: 1.0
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
          text: "Clear all"
          font.family: UserInterface.textFont
          font.pixelSize: root.labelFontSize
          font.weight: Font.DemiBold
          color: Theme.text
        }
      }

      Ripple {
        id: clearRipple
        cornerRadius: parent.radius
        rippleColor: Theme.primary
      }

      MouseArea {
        id: clearMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPressed: mouse => clearRipple.trigger(mouse.x, mouse.y)
        onClicked: NotificationService.requestClearAll(Motion.durationShort)
      }
    }
  }

  Item {
    id: emptyState
    visible: NotificationService.isEmpty
    Layout.fillWidth: true
    Layout.fillHeight: true
    Layout.bottomMargin: root.layoutSpace
    opacity: NotificationService.isEmpty ? 1.0 : 0.0

    Behavior on opacity {
      NumberAnimation {
        duration: Motion.durationShort
        easing.type: Easing.InOutCubic
      }
    }

    ColumnLayout {
      id: emptyCol
      anchors.centerIn: parent
      spacing: root.sectionSpace

      Text {
        Layout.alignment: Qt.AlignHCenter
        text: NotificationService.doNotDisturb ? "notifications_off" : "notifications_none"
        font.family: UserInterface.iconFont
        font.pixelSize: root.emptyIconSize
        color: Theme.muted
      }

      Text {
        Layout.alignment: Qt.AlignHCenter
        text: NotificationService.doNotDisturb ? "Do Not Disturb is on" : "All caught up"
        font.family: UserInterface.textFont
        font.pixelSize: root.headerFontSize
        font.weight: Font.DemiBold
        color: Theme.text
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
    visible: !NotificationService.isEmpty
    Layout.fillWidth: true
    Layout.fillHeight: true
    Layout.leftMargin: root.layoutSpace
    Layout.rightMargin: root.layoutSpace
    Layout.bottomMargin: root.layoutSpace

    model: NotificationService.notificationGroups
    spacing: root.sectionSpace

    SmoothScroll {
      id: groupScroll
    }

    opacity: NotificationService.clearingAll ? 0.0 : 1.0
    layer.enabled: opacity > 0.0 && opacity < 1.0

    Behavior on opacity {
      NumberAnimation {
        duration: Motion.durationShort
        easing.type: Easing.InOutCubic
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
      readonly property bool cardDismissing: NotificationService.isCenterGroupDismissing(items)
      readonly property int headerHeight: UserInterface.size(root.winW, root.winH, "headlineSmall")
      readonly property int expandIconSize: UserInterface.size(root.winW, root.winH, "bodyWide")
      readonly property int iconBoxSize: UserInterface.size(root.winW, root.winH, "bodyLarge")
      readonly property int actionHeight: UserInterface.size(root.winW, root.winH, "titleSmall")
      readonly property int titleFontSize: UserInterface.size(root.winW, root.winH, "bodyCompact")
      readonly property int bodyFontSize: UserInterface.size(root.winW, root.winH, "labelLarge")

      Component.onCompleted: Qt.callLater(() => {
        shellReady = true;
      })

      width: groupList.width
      implicitHeight: cardDismissing ? 0 : cardContent.implicitHeight
      opacity: cardDismissing ? 0.0 : 1.0
      layer.enabled: opacity > 0.0 && opacity < 1.0
      radius: UserInterface.baseRadius
      color: Theme.surface
      clip: true

      Behavior on implicitHeight {
        enabled: centerGroupCard.shellReady
        NumberAnimation {
          duration: Motion.durationShort
          easing.type: Easing.Bezier
          easing.bezierCurve: Motion.expressiveSpatial
        }
      }

      Behavior on opacity {
        NumberAnimation {
          duration: Motion.durationShort
          easing.type: Easing.InOutCubic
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

          HoverPlate {
            radius: UserInterface.baseRadius
            surfaceColor: Theme.overlay
            hovered: groupHeaderMouse.containsMouse
            pressed: groupHeaderMouse.pressed
            pressedScale: 1.0
          }

          RowLayout {
            anchors.fill: parent
            anchors.leftMargin: root.sectionSpace
            anchors.rightMargin: root.sectionSpace
            spacing: root.sectionSpace

            Item {
              Layout.preferredWidth: centerGroupCard.iconBoxSize
              Layout.preferredHeight: centerGroupCard.iconBoxSize

              Image {
                id: appIconImg
                anchors.centerIn: parent
                width: Math.round(parent.width * 0.65)
                height: Math.round(parent.height * 0.65)
                source: centerGroupCard.appIcon ? ("image://icon/" + centerGroupCard.appIcon) : ""
                sourceSize: Qt.size(Math.round(centerGroupCard.iconBoxSize * 0.65), Math.round(centerGroupCard.iconBoxSize * 0.65))
                smooth: true
                visible: !NotificationService.isNiri(centerGroupCard.appName) && status === Image.Ready
              }

              Text {
                anchors.centerIn: parent
                visible: NotificationService.isNiri(centerGroupCard.appName) || appIconImg.status !== Image.Ready
                text: NotificationService.fallbackIconForApp(centerGroupCard.appName)
                font.family: UserInterface.iconFont
                font.pixelSize: centerGroupCard.iconBoxSize
                color: Theme.text
              }
            }

            Text {
              text: centerGroupCard.appName
              font.family: UserInterface.textFont
              font.pixelSize: centerGroupCard.titleFontSize
              font.weight: Font.DemiBold
              color: Theme.text
              elide: Text.ElideRight
              Layout.fillWidth: true
            }

            Rectangle {
              visible: centerGroupCard.remainingCount > 0
              Layout.preferredHeight: centerGroupCard.actionHeight
              Layout.preferredWidth: centerGroupCard.actionHeight
              radius: UserInterface.baseRadius
              color: Theme.overlay

              Text {
                id: countText
                anchors.centerIn: parent
                text: centerGroupCard.remainingCount
                font.family: UserInterface.textFont
                font.pixelSize: root.labelFontSize
                font.weight: Font.Bold
                color: Theme.info
              }
            }

            Text {
              text: "expand_more"
              font.family: UserInterface.iconFont
              font.pixelSize: centerGroupCard.expandIconSize
              color: Theme.muted
              rotation: centerGroupCard.collapsed ? 0 : 180

              Behavior on rotation {
                NumberAnimation {
                  duration: Motion.durationShort
                  easing.type: Easing.Bezier
                  easing.bezierCurve: Motion.expressiveSpatial
                }
              }
            }
          }

          Ripple {
            id: groupHeaderRipple
            cornerRadius: UserInterface.baseRadius
            rippleColor: Theme.primary
          }

          MouseArea {
            id: groupHeaderMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onPressed: mouse => groupHeaderRipple.trigger(mouse.x, mouse.y)
            onClicked: {
              if (centerGroupCard.appName.length > 0)
                NotificationService.toggleApp(centerGroupCard.appName);
            }
          }
        }

        ColumnLayout {
          visible: !centerGroupCard.collapsed
          Layout.fillWidth: true
          spacing: 0

          Repeater {
            model: centerGroupCard.items

            Item {
              id: notifRow
              required property var modelData
              required property int index

              readonly property int notifId: modelData ? modelData.id : -1
              readonly property bool rowDismissing: NotificationService.isCenterRowDismissing(notifId)

              Layout.fillWidth: true
              implicitHeight: rowDismissing ? 0 : (rowBody.implicitHeight + root.sectionSpace * 2)
              opacity: rowDismissing ? 0.0 : 1.0
              layer.enabled: opacity > 0.0 && opacity < 1.0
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
                  easing.type: Easing.InOutCubic
                }
              }

              Rectangle {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: root.sectionSpace
                anchors.rightMargin: root.sectionSpace
                height: 1
                color: Theme.overlay
                opacity: notifRow.index === 0 ? 0.85 : 0.55
              }

              ColumnLayout {
                id: rowBody
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.leftMargin: root.sectionSpace
                anchors.rightMargin: root.sectionSpace
                anchors.topMargin: root.gutterSpace
                spacing: root.gutterSpace

                RowLayout {
                  Layout.fillWidth: true
                  Layout.alignment: Qt.AlignTop
                  spacing: root.gutterSpace

                  ColumnLayout {
                    Layout.preferredWidth: 0
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignTop
                    spacing: root.gutterSpace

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
                        color: Theme.text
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
                      }
                    }

                    Text {
                      id: bodyLabel
                      visible: notifRow.modelData && notifRow.modelData.body.length > 0
                      text: notifRow.modelData ? notifRow.modelData.body : ""
                      textFormat: Text.PlainText
                      font.family: UserInterface.textFont
                      font.pixelSize: centerGroupCard.bodyFontSize
                      color: Theme.muted
                      wrapMode: Text.WordWrap
                      Layout.fillWidth: true
                    }
                  }

                  Rectangle {
                    Layout.preferredWidth: centerGroupCard.actionHeight
                    Layout.preferredHeight: centerGroupCard.actionHeight
                    Layout.alignment: Qt.AlignTop
                    radius: UserInterface.baseRadius
                    color: "transparent"

                    HoverPlate {
                      radius: parent.radius
                      surfaceColor: Theme.overlay
                      hovered: rowCloseMouse.containsMouse
                      pressed: rowCloseMouse.pressed
                    }

                    Text {
                      anchors.centerIn: parent
                      text: "close"
                      font.family: UserInterface.iconFont
                      font.pixelSize: centerGroupCard.iconBoxSize
                      color: rowCloseMouse.containsMouse ? Theme.text : Theme.muted
                    }

                    Ripple {
                      id: rowCloseRipple
                      cornerRadius: parent.radius
                      rippleColor: Theme.primary
                    }

                    MouseArea {
                      id: rowCloseMouse
                      anchors.fill: parent
                      hoverEnabled: true
                      cursorShape: Qt.PointingHandCursor
                      onPressed: mouse => rowCloseRipple.trigger(mouse.x, mouse.y)
                      onClicked: NotificationService.requestCenterDismiss(notifRow.modelData, Motion.durationShort)
                    }
                  }
                }

                RowLayout {
                  visible: notifRow.modelData && notifRow.modelData.actions.length > 0
                  Layout.topMargin: root.sectionSpace
                  spacing: root.sectionSpace

                  Repeater {
                    model: notifRow.modelData ? notifRow.modelData.actions : []

                    Rectangle {
                      required property var modelData
                      implicitWidth: actionLabel.implicitWidth + root.sectionSpace * 2
                      implicitHeight: centerGroupCard.actionHeight
                      radius: UserInterface.baseRadius
                      color: Theme.overlay

                      HoverPlate {
                        radius: parent.radius
                        surfaceColor: Theme.subtle
                        hovered: actionMouse.containsMouse
                        pressed: actionMouse.pressed
                      }

                      Text {
                        id: actionLabel
                        anchors.centerIn: parent
                        text: modelData.text
                        font.family: UserInterface.textFont
                        font.pixelSize: root.labelFontSize
                        font.weight: Font.Medium
                        color: Theme.text
                      }

                      Ripple {
                        id: actionRipple
                        cornerRadius: parent.radius
                        rippleColor: Theme.primary
                      }

                      MouseArea {
                        id: actionMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onPressed: mouse => actionRipple.trigger(mouse.x, mouse.y)
                        onClicked: NotificationService.invokeAction(notifRow.modelData, modelData, false)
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
