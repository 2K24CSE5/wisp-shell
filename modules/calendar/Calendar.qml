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
  cardWidthFor: (w, h) => UserInterface.size(w, h, "calendarWidth")
  cardHeightFor: (w, h) => 0
  onDismissed: CalendarService.close()

  Item {
    id: root

    property real winW: 0
    property real winH: 0

    property int viewYear: CalendarService.currentYear
    property int viewMonth: CalendarService.currentMonth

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

    readonly property bool viewingCurrentMonth: viewYear === CalendarService.currentYear && viewMonth === CalendarService.currentMonth
    readonly property string monthYearText: Qt.formatDate(new Date(viewYear, viewMonth, 1), "MMMM yyyy")
    readonly property var weekdayLabels: ["S", "M", "T", "W", "T", "F", "S"]

    readonly property var calendarDays: {
      const firstDay = new Date(viewYear, viewMonth, 1);
      const startWeekday = firstDay.getDay();
      const daysInMonth = new Date(viewYear, viewMonth + 1, 0).getDate();
      const daysInPrevMonth = new Date(viewYear, viewMonth, 0).getDate();
      const cells = [];

      for (let i = startWeekday - 1; i >= 0; i--) {
        cells.push({
          day: daysInPrevMonth - i,
          inMonth: false,
          isToday: false
        });
      }

      for (let d = 1; d <= daysInMonth; d++) {
        cells.push({
          day: d,
          inMonth: true,
          isToday: viewingCurrentMonth && d === CalendarService.currentDay
        });
      }

      const trailing = (7 - (cells.length % 7)) % 7;
      for (let t = 1; t <= trailing; t++) {
        cells.push({
          day: t,
          inMonth: false,
          isToday: false
        });
      }

      return cells;
    }

    function stepMonth(delta: int): void {
      const next = new Date(viewYear, viewMonth + delta, 1);
      viewYear = next.getFullYear();
      viewMonth = next.getMonth();
    }

    function goToToday(): void {
      viewYear = CalendarService.currentYear;
      viewMonth = CalendarService.currentMonth;
    }

    Connections {
      target: CalendarService
      function onIsOpenChanged(): void {
        if (CalendarService.isOpen)
          root.goToToday();
      }
    }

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
          visible: !root.viewingCurrentMonth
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
            onClicked: root.goToToday()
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
              text: root.monthYearText
              font.family: UserInterface.textFont
              font.pixelSize: root.labelFontSize
              font.weight: Font.DemiBold
              color: Theme.text
              verticalAlignment: Text.AlignVCenter
            }

            Rectangle {
              Layout.preferredWidth: root.navButtonSize
              Layout.preferredHeight: root.navButtonSize
              radius: UserInterface.baseRadius
              color: "transparent"
              clip: true

              HoverPlate {
                radius: parent.radius
                surfaceColor: Theme.overlay
                hovered: prevMouse.containsMouse
                pressed: prevMouse.pressed
              }

              Ripple {
                id: prevRipple
                cornerRadius: parent.radius
                rippleColor: Theme.primary
              }

              Text {
                anchors.centerIn: parent
                text: "chevron_left"
                font.family: UserInterface.iconFont
                font.pixelSize: root.iconSize
                color: Theme.text
              }

              MouseArea {
                id: prevMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onPressed: mouse => prevRipple.trigger(mouse.x, mouse.y)
                onClicked: root.stepMonth(-1)
              }
            }

            Rectangle {
              Layout.preferredWidth: root.navButtonSize
              Layout.preferredHeight: root.navButtonSize
              radius: UserInterface.baseRadius
              color: "transparent"
              clip: true

              HoverPlate {
                radius: parent.radius
                surfaceColor: Theme.overlay
                hovered: nextMouse.containsMouse
                pressed: nextMouse.pressed
              }

              Ripple {
                id: nextRipple
                cornerRadius: parent.radius
                rippleColor: Theme.primary
              }

              Text {
                anchors.centerIn: parent
                text: "chevron_right"
                font.family: UserInterface.iconFont
                font.pixelSize: root.iconSize
                color: Theme.text
              }

              MouseArea {
                id: nextMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onPressed: mouse => nextRipple.trigger(mouse.x, mouse.y)
                onClicked: root.stepMonth(1)
              }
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
              model: root.calendarDays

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
