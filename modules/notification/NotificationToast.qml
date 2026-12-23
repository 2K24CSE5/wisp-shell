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
  readonly property int iconBoxSize: UserInterface.size(winW, winH, "bodyWide")
  readonly property int actionHeight: UserInterface.size(winW, winH, "titleMedium")
  readonly property int iconFontSize: UserInterface.size(winW, winH, "bodyLarge")
  readonly property int titleFontSize: UserInterface.size(winW, winH, "bodyCompact")
  readonly property int bodyFontSize: UserInterface.size(winW, winH, "labelLarge")
  readonly property int metaFontSize: UserInterface.size(winW, winH, "labelMedium")

  spacing: sectionSpace

  Repeater {
    model: NotificationService.toastGroups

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
      layer.enabled: opacity > 0.0 && opacity < 1.0
      clip: cardDismissing

      Behavior on implicitHeight {
        enabled: toastGroupItem.shellReady
        NumberAnimation {
          duration: Motion.durationShort
          easing.type: Easing.Bezier
          easing.bezierCurve: Motion.expressiveSpatial
        }
      }

      Behavior on opacity {
        enabled: toastGroupItem.cardDismissing
        NumberAnimation {
          duration: Motion.durationShort
          easing.type: Easing.InOutCubic
        }
      }

      Rectangle {
        id: toastShell
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        implicitHeight: toastColumn.implicitHeight
        height: toastColumn.implicitHeight
        radius: UserInterface.baseRadius
        color: Theme.background
        clip: true

        Behavior on height {
          enabled: toastGroupItem.shellReady
          NumberAnimation {
            duration: Motion.durationShort
            easing.type: Easing.Bezier
            easing.bezierCurve: Motion.expressiveSpatial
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
              readonly property string inlineMsg: NotificationService.inlineMessage(modelData)
              readonly property var actionsList: (modelData && modelData.actions) ? modelData.actions : []
              readonly property bool messageExpanded: NotificationService.isNotifExpanded(notifId)
              readonly property bool hasExpandableMessage: NotificationService.hasExpandableMessage(modelData, messageText.truncated)
              readonly property bool shouldHide: !entered || rowDismissing || toastGroupItem.cardDismissing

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
              scale: shouldHide ? 0.97 : 1.0
              transformOrigin: Item.TopRight
              layer.enabled: opacity > 0.0 && opacity < 1.0
              clip: true

              Behavior on implicitHeight {
                enabled: toastItem.rowDismissing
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

              Behavior on scale {
                NumberAnimation {
                  duration: Motion.durationShort
                  easing.type: Easing.Bezier
                  easing.bezierCurve: Motion.expressiveSpatial
                }
              }

              Rectangle {
                visible: toastItem.index > 0
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: root.sectionSpace
                anchors.rightMargin: root.sectionSpace
                height: 1
                color: Theme.overlay
                opacity: 0.7
              }

              ColumnLayout {
                id: toastItemLayout
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                spacing: 0

                RowLayout {
                  Layout.fillWidth: true
                  Layout.alignment: Qt.AlignTop
                  Layout.leftMargin: root.sectionSpace
                  Layout.rightMargin: root.sectionSpace
                  Layout.topMargin: root.sectionSpace
                  Layout.bottomMargin: toastItem.actionsList.length > 0 ? root.gutterSpace : root.sectionSpace
                  spacing: root.sectionSpace

                  Item {
                    Layout.preferredWidth: root.iconBoxSize
                    Layout.preferredHeight: root.actionHeight
                    Layout.alignment: Qt.AlignTop

                    Image {
                      id: toastIconImg
                      anchors.centerIn: parent
                      width: root.iconFontSize
                      height: root.iconFontSize
                      source: toastGroupItem.appIcon ? ("image://icon/" + toastGroupItem.appIcon) : ""
                      sourceSize: Qt.size(root.iconFontSize, root.iconFontSize)
                      smooth: true
                      visible: !NotificationService.isNiri(toastGroupItem.appName) && status === Image.Ready && !toastItem.rowCritical
                    }

                    Text {
                      anchors.centerIn: parent
                      visible: NotificationService.isNiri(toastGroupItem.appName) || toastIconImg.status !== Image.Ready || toastItem.rowCritical
                      text: toastItem.rowCritical ? "priority_high" : (NotificationService.isNiri(toastGroupItem.appName) ? "local_fire_department" : "lightbulb")
                      font.family: UserInterface.iconFont
                      font.pixelSize: root.iconFontSize
                      color: toastItem.rowCritical ? Theme.error : Theme.text
                    }
                  }

                  ColumnLayout {
                    Layout.preferredWidth: 0
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignTop
                    Layout.topMargin: Math.max(0, Math.round((root.actionHeight - root.titleFontSize) / 2) - 3)
                    spacing: root.gutterSpace

                    Text {
                      text: toastGroupItem.appName
                      textFormat: Text.PlainText
                      font.family: UserInterface.textFont
                      font.pixelSize: root.titleFontSize
                      font.weight: Font.Bold
                      color: toastItem.rowCritical ? Theme.error : Theme.text
                      maximumLineCount: 1
                      elide: Text.ElideRight
                      Layout.fillWidth: true
                      Layout.alignment: Qt.AlignTop
                    }

                    Text {
                      id: messageText
                      visible: toastItem.inlineMsg.length > 0
                      text: toastItem.inlineMsg
                      textFormat: Text.PlainText
                      font.family: UserInterface.textFont
                      font.pixelSize: root.bodyFontSize
                      font.weight: Font.Normal
                      color: Theme.muted
                      wrapMode: Text.Wrap
                      maximumLineCount: toastItem.messageExpanded ? 8 : 2
                      elide: Text.ElideRight
                      Layout.fillWidth: true
                      Layout.alignment: Qt.AlignTop
                    }
                  }

                  ColumnLayout {
                    Layout.alignment: Qt.AlignTop
                    spacing: root.gutterSpace

                    Rectangle {
                      Layout.preferredWidth: root.actionHeight
                      Layout.preferredHeight: root.actionHeight
                      Layout.alignment: Qt.AlignTop
                      radius: UserInterface.baseRadius
                      color: "transparent"

                      HoverPlate {
                        surfaceColor: Theme.overlay
                        hovered: toastCloseMouse.containsMouse
                        pressed: toastCloseMouse.pressed
                      }

                      Text {
                        anchors.centerIn: parent
                        text: "close"
                        font.family: UserInterface.iconFont
                        font.pixelSize: root.iconFontSize
                        color: toastCloseMouse.containsMouse ? Theme.text : Theme.muted
                      }

                      Ripple {
                        id: toastCloseRipple
                        cornerRadius: parent.radius
                        rippleColor: Theme.primary
                      }

                      MouseArea {
                        id: toastCloseMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onPressed: mouse => toastCloseRipple.trigger(mouse.x, mouse.y)
                        onClicked: NotificationService.requestToastClose(toastGroupItem.appName, toastGroupItem.items, toastItem.modelData, Motion.durationShort)
                      }
                    }

                    Rectangle {
                      visible: toastItem.hasExpandableMessage
                      Layout.preferredWidth: root.actionHeight
                      Layout.preferredHeight: root.actionHeight
                      Layout.alignment: Qt.AlignTop
                      radius: UserInterface.baseRadius
                      color: "transparent"

                      HoverPlate {
                        surfaceColor: Theme.overlay
                        hovered: toastExpandMouse.containsMouse
                        pressed: toastExpandMouse.pressed
                      }

                      Text {
                        anchors.centerIn: parent
                        text: "expand_more"
                        font.family: UserInterface.iconFont
                        font.pixelSize: root.iconFontSize
                        color: toastExpandMouse.containsMouse ? Theme.text : Theme.muted
                        rotation: toastItem.messageExpanded ? 180 : 0

                        Behavior on rotation {
                          NumberAnimation {
                            duration: Motion.durationShort
                            easing.type: Easing.Bezier
                            easing.bezierCurve: Motion.expressiveSpatial
                          }
                        }
                      }

                      Ripple {
                        id: toastExpandRipple
                        cornerRadius: parent.radius
                        rippleColor: Theme.primary
                      }

                      MouseArea {
                        id: toastExpandMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onPressed: mouse => toastExpandRipple.trigger(mouse.x, mouse.y)
                        onClicked: NotificationService.toggleNotifExpanded(toastItem.notifId)
                      }
                    }
                  }
                }

                Flow {
                  visible: toastItem.actionsList.length > 0
                  Layout.preferredWidth: 0
                  Layout.fillWidth: true
                  Layout.alignment: Qt.AlignTop
                  Layout.leftMargin: root.sectionSpace + root.iconBoxSize + root.sectionSpace
                  Layout.rightMargin: root.sectionSpace
                  Layout.topMargin: root.sectionSpace
                  Layout.bottomMargin: root.sectionSpace
                  spacing: root.sectionSpace

                  Repeater {
                    model: toastItem.actionsList

                    Rectangle {
                      required property var modelData
                      width: toastActionLabel.implicitWidth + root.sectionSpace * 2
                      height: root.actionHeight
                      radius: UserInterface.baseRadius
                      color: Theme.surface

                      HoverPlate {
                        radius: parent.radius
                        surfaceColor: Theme.overlay
                        hovered: toastActionMouse.containsMouse
                        pressed: toastActionMouse.pressed
                      }

                      Text {
                        id: toastActionLabel
                        anchors.centerIn: parent
                        text: modelData.text
                        font.family: UserInterface.textFont
                        font.pixelSize: root.metaFontSize
                        font.weight: Font.Medium
                        color: Theme.text
                      }

                      Ripple {
                        id: toastActionRipple
                        cornerRadius: parent.radius
                        rippleColor: toastActionMouse.containsMouse ? Theme.background : Theme.primary
                      }

                      MouseArea {
                        id: toastActionMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onPressed: mouse => toastActionRipple.trigger(mouse.x, mouse.y)
                        onClicked: NotificationService.invokeAction(toastItem.modelData, modelData, true)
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
