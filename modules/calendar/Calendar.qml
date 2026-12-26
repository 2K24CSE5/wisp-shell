pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services
import qs.configs

Modal {
  id: calendarModal
  namespace: "wisp-calendar"
  open: CalendarService.isOpen
  needsKeyboard: true
  anchoredToRect: CalendarService.anchorRect.width > 0
  anchorRect: CalendarService.anchorRect
  anchorAbove: !WidgetsService.widgetsAtTop
  cardWidthFor: (w, h) => UserInterface.size(w, h, "calendarWidth")
  cardHeightFor: (w, h) => 0
  onDismissed: CalendarService.close()

  Item {
    id: root

    property real winW: 0
    property real winH: 0

    readonly property int layoutSpace: UserInterface.space(winW, winH, "layout")
    readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
    readonly property int gutterSpace: UserInterface.space(winW, winH, "gutter")

    readonly property int headerFontSize: UserInterface.size(winW, winH, "bodyWide")
    readonly property int heroFontSize: UserInterface.size(winW, winH, "titleLarge")
    readonly property int titleFontSize: UserInterface.size(winW, winH, "bodyLarge")
    readonly property int labelFontSize: UserInterface.size(winW, winH, "bodyCompact")
    readonly property int subLabelFontSize: UserInterface.size(winW, winH, "labelMedium")
    readonly property int iconSize: UserInterface.size(winW, winH, "bodyLarge")
    readonly property int navButtonSize: UserInterface.size(winW, winH, "titleMedium")
    readonly property int dayCellSize: UserInterface.size(winW, winH, "titleMedium")

    readonly property var weekdayLabels: ["S", "M", "T", "W", "T", "F", "S"]

    implicitHeight: bodyLayout.implicitHeight + (layoutSpace * 2)

    ColumnLayout {
      id: bodyLayout
      anchors {
        left: parent.left
        right: parent.right
        top: parent.top
        margins: root.layoutSpace
      }
      spacing: root.layoutSpace

      RowLayout {
        Layout.fillWidth: true
        spacing: root.sectionSpace

        Text {
          Layout.fillWidth: true
          text: "Calendar"
          font.family: UserInterface.textFont
          font.pixelSize: root.headerFontSize
          font.weight: Font.Bold
          color: Theme.text
          verticalAlignment: Text.AlignVCenter
        }

        Rectangle {
          visible: !CalendarService.viewingCurrentMonth
          radius: height / 2
          color: Theme.surface
          clip: true
          implicitWidth: todayLabel.implicitWidth + (root.sectionSpace * 2)
          implicitHeight: todayLabel.implicitHeight + (root.gutterSpace * 4)

          HoverPlate {
            radius: parent.radius
            surfaceColor: Theme.overlay
            hovered: todayMouse.containsMouse
            pressed: todayMouse.pressed
          }

          Ripple {
            id: todayRipple
            cornerRadius: parent.radius
            rippleColor: Theme.primary
          }

          Text {
            id: todayLabel
            anchors.centerIn: parent
            text: "Today"
            font.family: UserInterface.textFont
            font.pixelSize: root.subLabelFontSize
            font.weight: Font.DemiBold
            color: Theme.primary
          }

          MouseArea {
            id: todayMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onPressed: mouse => todayRipple.trigger(mouse.x, mouse.y)
            onClicked: CalendarService.goToToday()
          }
        }
      }

      Rectangle {
        Layout.fillWidth: true
        radius: UserInterface.baseRadius
        color: Theme.surface
        implicitHeight: clockCol.implicitHeight + (root.layoutSpace * 2)

        ColumnLayout {
          id: clockCol
          anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            margins: root.layoutSpace
          }
          spacing: root.gutterSpace

          RowLayout {
            Layout.fillWidth: true
            spacing: root.sectionSpace

            Text {
              text: String(CalendarService.hours12).padStart(2, "0") + ":" + CalendarService.minutes
              font.family: UserInterface.textFont
              font.pixelSize: root.heroFontSize
              font.weight: Font.Bold
              color: Theme.text
              lineHeight: 1.0
            }

            ColumnLayout {
              spacing: 0
              Layout.alignment: Qt.AlignVCenter

              Text {
                text: CalendarService.seconds
                font.family: UserInterface.textFont
                font.pixelSize: root.subLabelFontSize
                font.weight: Font.DemiBold
                color: Theme.primary
                lineHeight: 1.0
              }

              Text {
                text: CalendarService.period
                font.family: UserInterface.textFont
                font.pixelSize: root.subLabelFontSize
                font.weight: Font.Medium
                color: Theme.muted
                lineHeight: 1.0
              }
            }

            Item {
              Layout.fillWidth: true
            }
          }

          Text {
            text: CalendarService.fullDateText
            font.family: UserInterface.textFont
            font.pixelSize: root.subLabelFontSize
            color: Theme.muted
            elide: Text.ElideRight
            Layout.fillWidth: true
          }
        }
      }

      Rectangle {
        Layout.fillWidth: true
        radius: UserInterface.baseRadius
        color: Theme.surface
        implicitHeight: calendarCol.implicitHeight + (root.layoutSpace * 2)

        ColumnLayout {
          id: calendarCol
          anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            margins: root.layoutSpace
          }
          spacing: root.sectionSpace

          RowLayout {
            Layout.fillWidth: true
            spacing: root.sectionSpace

            Text {
              Layout.fillWidth: true
              text: CalendarService.monthYearText
              font.family: UserInterface.textFont
              font.pixelSize: root.labelFontSize
              font.weight: Font.DemiBold
              color: Theme.text
              verticalAlignment: Text.AlignVCenter
            }

            IconButton {
              Layout.preferredWidth: root.navButtonSize
              Layout.preferredHeight: root.navButtonSize
              winW: root.winW
              winH: root.winH
              icon: "chevron_left"
              buttonSize: root.navButtonSize
              iconSize: root.iconSize
              backgroundColor: "transparent"
              onClicked: CalendarService.stepMonth(-1)
            }

            IconButton {
              Layout.preferredWidth: root.navButtonSize
              Layout.preferredHeight: root.navButtonSize
              winW: root.winW
              winH: root.winH
              icon: "chevron_right"
              buttonSize: root.navButtonSize
              iconSize: root.iconSize
              backgroundColor: "transparent"
              onClicked: CalendarService.stepMonth(1)
            }
          }

          GridLayout {
            Layout.fillWidth: true
            columns: 7
            rowSpacing: root.gutterSpace
            columnSpacing: root.gutterSpace

            Repeater {
              model: root.weekdayLabels

              delegate: Text {
                required property string modelData
                Layout.fillWidth: true
                Layout.preferredHeight: root.dayCellSize * 0.72
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: modelData
                font.family: UserInterface.textFont
                font.pixelSize: root.subLabelFontSize
                font.weight: Font.DemiBold
                color: Theme.muted
              }
            }

            Repeater {
              model: CalendarService.calendarDays

              delegate: Item {
                id: dayCell
                required property var modelData

                Layout.fillWidth: true
                Layout.preferredHeight: root.dayCellSize

                Rectangle {
                  anchors.centerIn: parent
                  width: Math.min(parent.width, parent.height)
                  height: width
                  radius: height / 2
                  color: dayCell.modelData.isToday ? Theme.primary : "transparent"

                  Text {
                    anchors.centerIn: parent
                    text: dayCell.modelData.day
                    font.family: UserInterface.textFont
                    font.pixelSize: root.subLabelFontSize
                    font.weight: dayCell.modelData.isToday ? Font.Bold : Font.Medium
                    color: dayCell.modelData.isToday ? Theme.background : (dayCell.modelData.inMonth ? Theme.text : Theme.muted)
                    opacity: dayCell.modelData.inMonth ? 1.0 : 0.45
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
