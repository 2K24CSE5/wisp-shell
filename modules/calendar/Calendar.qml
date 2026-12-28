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
  onOpenedOnPrimary: item => {
    if (item && typeof item.forceActiveFocus === "function")
      Qt.callLater(() => item.forceActiveFocus());
  }

  Item {
    id: root

    property real winW: 0
    property real winH: 0

    readonly property int layoutSpace: UserInterface.space(winW, winH, "layout")
    readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
    readonly property int gutterSpace: UserInterface.space(winW, winH, "gutter")

    readonly property int headerFontSize: UserInterface.size(winW, winH, "bodyLarge")
    readonly property int heroFontSize: UserInterface.size(winW, winH, "headlineMedium")
    readonly property int labelFontSize: UserInterface.size(winW, winH, "bodyCompact")
    readonly property int subLabelFontSize: UserInterface.size(winW, winH, "labelMedium")
    readonly property int iconSize: UserInterface.size(winW, winH, "bodyLarge")
    readonly property int navButtonSize: UserInterface.size(winW, winH, "titleMedium")
    readonly property int dayCellSize: UserInterface.size(winW, winH, "titleMedium")

    readonly property var weekdayLabels: ["S", "M", "T", "W", "T", "F", "S"]
    readonly property int monthKey: CalendarService.viewYear * 12 + CalendarService.viewMonth
    property int navDirection: 1
    property int lastMonthKey: monthKey
    property string selectedDayKey: ""

    focus: true

    Keys.onLeftPressed: CalendarService.stepMonth(-1)
    Keys.onRightPressed: CalendarService.stepMonth(1)
    Keys.onPressed: event => {
      if (event.key === Qt.Key_Home) {
        CalendarService.goToToday();
        event.accepted = true;
      }
    }

    onMonthKeyChanged: {
      if (monthKey === lastMonthKey)
        return;
      navDirection = monthKey > lastMonthKey ? 1 : -1;
      lastMonthKey = monthKey;
      monthSwapAnim.restart();
    }

    ParallelAnimation {
      id: monthSwapAnim

      NumberAnimation {
        targets: [calendarGrid, monthTitle]
        property: "opacity"
        from: 0.0
        to: 1.0
        duration: Motion.durationShort
        easing.type: Easing.OutCubic
      }

      NumberAnimation {
        targets: [monthTranslate, titleTranslate]
        property: "x"
        from: root.navDirection * root.layoutSpace
        to: 0
        duration: Motion.durationShort
        easing.type: Easing.OutCubic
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
        Layout.fillWidth: true
        radius: UserInterface.baseRadius
        color: Theme.surface
        implicitHeight: clockRow.implicitHeight + (root.layoutSpace * 2)

        RowLayout {
          id: clockRow
          anchors {
            left: parent.left
            right: parent.right
            verticalCenter: parent.verticalCenter
            leftMargin: root.layoutSpace
            rightMargin: root.layoutSpace
          }
          spacing: root.sectionSpace

          RowLayout {
            Layout.alignment: Qt.AlignVCenter
            spacing: root.gutterSpace * 2

            Text {
              text: (Config.clock24Hour ? String(CalendarService.hours24) : String(CalendarService.hours12)).padStart(2, "0") + ":" + CalendarService.minutes
              font.family: UserInterface.textFont
              font.pixelSize: root.heroFontSize
              font.weight: Font.Bold
              color: Theme.text
              lineHeight: 1.0
              Layout.alignment: Qt.AlignVCenter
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
                visible: !Config.clock24Hour
                text: CalendarService.period
                font.family: UserInterface.textFont
                font.pixelSize: root.subLabelFontSize
                font.weight: Font.Medium
                color: Theme.muted
                lineHeight: 1.0
              }
            }
          }

          Item {
            Layout.fillWidth: true
          }

          ColumnLayout {
            Layout.alignment: Qt.AlignVCenter
            spacing: 0

            Text {
              Layout.alignment: Qt.AlignRight
              horizontalAlignment: Text.AlignRight
              text: CalendarService.weekdayText
              font.family: UserInterface.textFont
              font.pixelSize: root.subLabelFontSize
              font.weight: Font.DemiBold
              color: Theme.primary
            }

            Text {
              Layout.alignment: Qt.AlignRight
              horizontalAlignment: Text.AlignRight
              text: CalendarService.dayMonthText + ", " + CalendarService.currentYear
              font.family: UserInterface.textFont
              font.pixelSize: root.labelFontSize
              font.weight: Font.Medium
              color: Theme.text
            }
          }
        }
      }

      Rectangle {
        Layout.fillWidth: true
        radius: UserInterface.baseRadius
        color: Theme.surface
        clip: true
        implicitHeight: calendarCol.implicitHeight + (root.layoutSpace * 2)

        WheelHandler {
          acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
          grabPermissions: PointerHandler.CanTakeOverFromAnything
          onWheel: event => {
            const delta = event.angleDelta.y !== 0 ? event.angleDelta.y : event.angleDelta.x;
            if (delta === 0)
              return;
            CalendarService.stepMonth(delta > 0 ? -1 : 1);
            event.accepted = true;
          }
        }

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
              id: monthTitle
              Layout.fillWidth: true
              text: CalendarService.monthYearText
              font.family: UserInterface.textFont
              font.pixelSize: root.labelFontSize
              font.weight: Font.DemiBold
              color: Theme.text
              verticalAlignment: Text.AlignVCenter

              transform: Translate {
                id: titleTranslate
                x: 0
              }
            }

            RowLayout {
              spacing: root.gutterSpace

              IconButton {
                Layout.preferredWidth: root.navButtonSize
                Layout.preferredHeight: root.navButtonSize
                winW: root.winW
                winH: root.winH
                icon: "chevron_left"
                buttonSize: root.navButtonSize
                iconSize: root.iconSize
                topLeftRadius: UserInterface.baseRadius
                bottomLeftRadius: UserInterface.baseRadius
                topRightRadius: UserInterface.innerRadius
                bottomRightRadius: UserInterface.innerRadius
                backgroundColor: Theme.overlay
                inactiveHoverColor: Theme.subtle
                onClicked: CalendarService.stepMonth(-1)
              }

              IconButton {
                Layout.preferredWidth: root.navButtonSize
                Layout.preferredHeight: root.navButtonSize
                winW: root.winW
                winH: root.winH
                icon: "today"
                buttonSize: root.navButtonSize
                iconSize: root.iconSize
                radius: UserInterface.innerRadius
                backgroundColor: Theme.overlay
                inactiveHoverColor: Theme.subtle
                iconColor: CalendarService.viewingCurrentMonth ? Theme.muted : Theme.text
                hoverIconColor: Theme.text
                interactive: !CalendarService.viewingCurrentMonth
                onClicked: CalendarService.goToToday()
              }

              IconButton {
                Layout.preferredWidth: root.navButtonSize
                Layout.preferredHeight: root.navButtonSize
                winW: root.winW
                winH: root.winH
                icon: "chevron_right"
                buttonSize: root.navButtonSize
                iconSize: root.iconSize
                topLeftRadius: UserInterface.innerRadius
                bottomLeftRadius: UserInterface.innerRadius
                topRightRadius: UserInterface.baseRadius
                bottomRightRadius: UserInterface.baseRadius
                backgroundColor: Theme.overlay
                inactiveHoverColor: Theme.subtle
                onClicked: CalendarService.stepMonth(1)
              }
            }
          }

          GridLayout {
            id: calendarGrid
            Layout.fillWidth: true
            columns: 7
            rowSpacing: root.gutterSpace
            columnSpacing: root.gutterSpace

            transform: Translate {
              id: monthTranslate
              x: 0
            }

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
                readonly property string cellKey: modelData.year + "-" + modelData.month + "-" + modelData.day
                readonly property bool isSelected: !modelData.isToday && root.selectedDayKey === cellKey

                Layout.fillWidth: true
                Layout.preferredHeight: root.dayCellSize

                InteractiveSurface {
                  anchors.centerIn: parent
                  width: Math.min(parent.width, parent.height)
                  height: width
                  radius: UserInterface.baseRadius
                  color: dayCell.modelData.isToday ? Theme.primary : (dayCell.isSelected ? Theme.overlay : "transparent")
                  hoverColor: dayCell.modelData.isToday ? Theme.primary : Theme.overlay
                  rippleColor: dayCell.modelData.isToday ? Theme.background : Theme.primary
                  showHover: !dayCell.modelData.isToday
                  pressedScale: 0.92
                  onClicked: {
                    if (dayCell.modelData.isToday) {
                      root.selectedDayKey = "";
                      return;
                    }
                    root.selectedDayKey = root.selectedDayKey === dayCell.cellKey ? "" : dayCell.cellKey;
                    if (!dayCell.modelData.inMonth) {
                      CalendarService.viewYear = dayCell.modelData.year;
                      CalendarService.viewMonth = dayCell.modelData.month;
                    }
                  }

                  Text {
                    anchors.centerIn: parent
                    text: dayCell.modelData.day
                    font.family: UserInterface.textFont
                    font.pixelSize: root.subLabelFontSize
                    font.weight: (dayCell.modelData.isToday || dayCell.isSelected) ? Font.Bold : Font.Medium
                    color: dayCell.modelData.isToday ? Theme.background : (dayCell.modelData.inMonth ? Theme.text : Theme.muted)
                    opacity: (dayCell.modelData.inMonth || dayCell.isSelected) ? 1.0 : 0.4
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
