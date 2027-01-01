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
  closeOnEscape: !calendarModal.hasActiveNoteInput
  property bool hasActiveNoteInput: false
  anchoredToRect: CalendarService.anchorRect.width > 0
  anchorRect: CalendarService.anchorRect
  anchorAbove: true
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
    readonly property int composerHeight: UserInterface.size(winW, winH, "titleLarge")
    readonly property int dayCellSize: UserInterface.size(winW, winH, "titleMedium")
    readonly property int dotSize: Math.max(4, root.gutterSpace)

    readonly property var weekdayLabels: {
      const base = Config.calendarWeekStartMonday ? ["M", "T", "W", "T", "F", "S", "S"] : ["S", "M", "T", "W", "T", "F", "S"];
      return Config.calendarShowWeekNumbers ? ["W"].concat(base) : base;
    }
    readonly property int monthKey: CalendarService.viewYear * 12 + CalendarService.viewMonth
    property int navDirection: 1
    property int lastMonthKey: monthKey
    property int editingNoteIndex: -1
    property bool noteComposerOpen: false
    property string selectedDayKey: CalendarService.dateKey(CalendarService.currentYear, CalendarService.currentMonth, CalendarService.currentDay)
    onSelectedDayKeyChanged: {
      editingNoteIndex = -1;
      noteComposerOpen = false;
      dayFadeAnim.restart();
    }
    property bool pickerOpen: false
    property int pickerYear: CalendarService.viewYear
    readonly property var monthShortNames: ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
    readonly property var selectedDayInfo: {
      if (!selectedDayKey)
        return null;
      const parts = selectedDayKey.split("-");
      if (parts.length !== 3)
        return null;
      const y = parseInt(parts[0], 10);
      const m = parseInt(parts[1], 10) - 1;
      const d = parseInt(parts[2], 10);
      if (Number.isNaN(y) || Number.isNaN(m) || Number.isNaN(d))
        return null;
      const dt = new Date(y, m, d);
      return {
        key: selectedDayKey,
        full: CalendarService.formattedDate(dt),
        relative: CalendarService.relativeDayText(y, m, d),
        notes: CalendarService.notesFor(selectedDayKey),
        holidays: CalendarService.holidaysFor(selectedDayKey)
      };
    }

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

    DirectionalSwapAnimation {
      id: monthSwapAnim
      fadeTargets: [calendarGrid, monthTitle]
      translateTargets: [monthTranslate, titleTranslate]
      direction: root.navDirection
      distance: root.layoutSpace
    }

    EffectAnimation {
      id: dayFadeAnim
      target: selectedDayCard
      property: "opacity"
      from: 0.45
      to: 1.0
      duration: Motion.durationShort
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

      Header {
        showBack: false
        winW: root.winW
        winH: root.winH
        title: "Calendar"
        fontSize: root.headerFontSize
      }

      Rectangle {
        Layout.fillWidth: true
        radius: UserInterface.baseRadius
        color: Theme.surfaceBackdrop
        implicitHeight: clockCol.implicitHeight + (root.layoutSpace * 2)

        ColumnLayout {
          id: clockCol
          anchors {
            left: parent.left
            right: parent.right
            verticalCenter: parent.verticalCenter
            leftMargin: root.layoutSpace
            rightMargin: root.layoutSpace
          }
          spacing: root.sectionSpace

          RowLayout {
            id: clockRow
            Layout.fillWidth: true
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
                  visible: Config.calendarShowSeconds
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
                text: CalendarService.formattedDate(CalendarService.now)
                font.family: UserInterface.textFont
                font.pixelSize: root.labelFontSize
                font.weight: Font.Medium
                color: Theme.text
              }
            }
          }
        }
      }

      Rectangle {
        Layout.fillWidth: true
        radius: UserInterface.baseRadius
        color: Theme.surfaceBackdrop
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

            InteractiveSurface {
              Layout.leftMargin: -Math.round(root.sectionSpace * 0.5)
              Layout.preferredWidth: monthTitleRow.implicitWidth + root.sectionSpace
              Layout.preferredHeight: root.navButtonSize
              radius: UserInterface.baseRadius
              color: "transparent"
              hoverColor: Theme.subtleTint
              rippleColor: Theme.primary
              onClicked: {
                root.pickerYear = CalendarService.viewYear;
                root.pickerOpen = !root.pickerOpen;
              }

              RowLayout {
                id: monthTitleRow
                anchors.centerIn: parent
                spacing: root.gutterSpace

                Text {
                  id: monthTitle
                  Layout.alignment: Qt.AlignVCenter
                  text: root.pickerOpen ? String(root.pickerYear) : CalendarService.monthYearText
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

                Text {
                  Layout.alignment: Qt.AlignVCenter
                  text: root.pickerOpen ? "expand_less" : "expand_more"
                  font.family: UserInterface.iconFont
                  font.pixelSize: root.iconSize
                  color: Theme.muted
                  verticalAlignment: Text.AlignVCenter
                }
              }
            }

            Item {
              Layout.fillWidth: true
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
                topRightRadius: UserInterface.baseRadius
                bottomRightRadius: UserInterface.baseRadius
                backgroundColor: Theme.overlayBackdrop
                inactiveHoverColor: Theme.subtleTint
                onClicked: {
                  if (root.pickerOpen)
                    root.pickerYear -= 1;
                  else
                    CalendarService.stepMonth(-1);
                }
              }

              IconButton {
                Layout.preferredWidth: root.navButtonSize
                Layout.preferredHeight: root.navButtonSize
                winW: root.winW
                winH: root.winH
                icon: "today"
                buttonSize: root.navButtonSize
                iconSize: root.iconSize
                radius: UserInterface.baseRadius
                backgroundColor: Theme.overlayBackdrop
                inactiveHoverColor: Theme.subtleTint
                iconColor: (CalendarService.viewingCurrentMonth && !root.pickerOpen) ? Theme.muted : Theme.text
                hoverIconColor: Theme.text
                interactive: !CalendarService.viewingCurrentMonth || root.pickerOpen
                onClicked: {
                  root.pickerOpen = false;
                  root.selectedDayKey = CalendarService.dateKey(CalendarService.currentYear, CalendarService.currentMonth, CalendarService.currentDay);
                  CalendarService.goToToday();
                }
              }

              IconButton {
                Layout.preferredWidth: root.navButtonSize
                Layout.preferredHeight: root.navButtonSize
                winW: root.winW
                winH: root.winH
                icon: "chevron_right"
                buttonSize: root.navButtonSize
                iconSize: root.iconSize
                topLeftRadius: UserInterface.baseRadius
                bottomLeftRadius: UserInterface.baseRadius
                topRightRadius: UserInterface.baseRadius
                bottomRightRadius: UserInterface.baseRadius
                backgroundColor: Theme.overlayBackdrop
                inactiveHoverColor: Theme.subtleTint
                onClicked: {
                  if (root.pickerOpen)
                    root.pickerYear += 1;
                  else
                    CalendarService.stepMonth(1);
                }
              }
            }
          }

          GridLayout {
            visible: root.pickerOpen
            opacity: root.pickerOpen ? 1.0 : 0.0
            scale: root.pickerOpen ? 1.0 : 0.96
            Layout.fillWidth: true
            columns: 3
            rowSpacing: root.gutterSpace * 2
            columnSpacing: root.gutterSpace * 2

            Behavior on opacity {
              EffectAnimation {
                duration: Motion.durationShort
              }
            }

            Behavior on scale {
              SpatialAnimation {
                duration: Motion.durationShort
              }
            }

            Repeater {
              model: root.monthShortNames

              delegate: InteractiveSurface {
                id: monthPickBtn
                required property string modelData
                required property int index
                readonly property bool isCurrent: root.pickerYear === CalendarService.viewYear && index === CalendarService.viewMonth

                Layout.fillWidth: true
                Layout.preferredHeight: root.dayCellSize
                radius: UserInterface.baseRadius
                color: isCurrent ? Theme.primary : Theme.overlayBackdrop
                hoverColor: isCurrent ? Qt.lighter(Theme.primary, 1.08) : Theme.subtleTint
                rippleColor: isCurrent ? Theme.background : Theme.primary
                onClicked: {
                  CalendarService.viewYear = root.pickerYear;
                  CalendarService.viewMonth = monthPickBtn.index;
                  root.pickerOpen = false;
                }

                Text {
                  anchors.centerIn: parent
                  text: monthPickBtn.modelData
                  font.family: UserInterface.textFont
                  font.pixelSize: root.labelFontSize
                  font.weight: monthPickBtn.isCurrent ? Font.Bold : Font.Medium
                  color: monthPickBtn.isCurrent ? Theme.background : Theme.text
                }
              }
            }
          }

          GridLayout {
            id: calendarGrid
            visible: !root.pickerOpen
            Layout.fillWidth: true
            columns: Config.calendarShowWeekNumbers ? 8 : 7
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
                required property int index
                readonly property bool isWeekHeader: Config.calendarShowWeekNumbers && index === 0
                Layout.fillWidth: true
                Layout.preferredHeight: root.dayCellSize * 0.72
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: modelData
                font.family: UserInterface.textFont
                font.pixelSize: root.subLabelFontSize
                font.weight: Font.DemiBold
                color: Theme.muted
                opacity: isWeekHeader ? 0.55 : 1.0
              }
            }

            Repeater {
              model: CalendarService.calendarCells

              delegate: Item {
                id: dayCell
                required property var modelData
                readonly property bool isWeekNum: Boolean(modelData.isWeekNum)
                readonly property string cellKey: isWeekNum ? "" : CalendarService.dateKey(modelData.year, modelData.month, modelData.day)
                readonly property bool isSelected: !isWeekNum && !modelData.isToday && root.selectedDayKey === cellKey
                readonly property bool cellHasNote: !isWeekNum && CalendarService.hasNotes(modelData.year, modelData.month, modelData.day)
                readonly property bool cellHasHoliday: !isWeekNum && CalendarService.hasHoliday(modelData.year, modelData.month, modelData.day)

                Layout.fillWidth: true
                Layout.preferredHeight: root.dayCellSize

                Text {
                  visible: dayCell.isWeekNum
                  anchors.centerIn: parent
                  text: dayCell.isWeekNum ? String(dayCell.modelData.week) : ""
                  font.family: UserInterface.textFont
                  font.pixelSize: root.subLabelFontSize
                  font.weight: Font.Medium
                  color: Theme.muted
                  opacity: 0.45
                }

                InteractiveSurface {
                  visible: !dayCell.isWeekNum
                  anchors.centerIn: parent
                  width: Math.min(parent.width, parent.height)
                  height: width
                  radius: UserInterface.baseRadius
                  color: (!dayCell.isWeekNum && dayCell.modelData.isToday) ? Theme.primary : (dayCell.isSelected ? Theme.primaryTint : "transparent")
                  hoverColor: (!dayCell.isWeekNum && dayCell.modelData.isToday) ? Theme.primary : Theme.subtleTint
                  rippleColor: (!dayCell.isWeekNum && dayCell.modelData.isToday) ? Theme.background : Theme.primary
                  showHover: !dayCell.isWeekNum && !dayCell.modelData.isToday
                  pressedScale: 0.92
                  onClicked: {
                    if (dayCell.isWeekNum)
                      return;
                    root.selectedDayKey = dayCell.cellKey;
                    if (!dayCell.modelData.inMonth) {
                      CalendarService.viewYear = dayCell.modelData.year;
                      CalendarService.viewMonth = dayCell.modelData.month;
                    }
                  }

                  Text {
                    anchors.centerIn: parent
                    text: dayCell.isWeekNum ? "" : String(dayCell.modelData.day)
                    font.family: UserInterface.textFont
                    font.pixelSize: root.subLabelFontSize
                    font.weight: (!dayCell.isWeekNum && (dayCell.modelData.isToday || dayCell.isSelected)) ? Font.Bold : Font.Medium
                    color: (!dayCell.isWeekNum && dayCell.modelData.isToday) ? Theme.background : (dayCell.isSelected ? Theme.primary : ((!dayCell.isWeekNum && dayCell.modelData.inMonth) ? Theme.text : Theme.muted))
                    opacity: (!dayCell.isWeekNum && (dayCell.modelData.inMonth || dayCell.isSelected)) ? 1.0 : 0.4
                  }

                  Row {
                    visible: dayCell.cellHasNote || dayCell.cellHasHoliday
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: root.gutterSpace
                    spacing: root.gutterSpace

                    Rectangle {
                      visible: dayCell.cellHasHoliday
                      width: root.dotSize
                      height: root.dotSize
                      radius: root.dotSize * 0.5
                      color: (!dayCell.isWeekNum && dayCell.modelData.isToday) ? Theme.background : Theme.warning
                    }

                    Rectangle {
                      visible: dayCell.cellHasNote
                      width: root.dotSize
                      height: root.dotSize
                      radius: root.dotSize * 0.5
                      color: (!dayCell.isWeekNum && dayCell.modelData.isToday) ? Theme.background : Theme.primary
                    }
                  }
                }
              }
            }
          }
        }
      }

      Surface {
        id: selectedDayCard
        card: true
        visible: !root.pickerOpen && root.selectedDayInfo !== null
        winW: root.winW
        winH: root.winH
        padX: root.layoutSpace
        padY: root.sectionSpace
        contentSpacing: root.gutterSpace * 2

        RowLayout {
          Layout.fillWidth: true
          spacing: root.sectionSpace

          Text {
            Layout.fillWidth: true
            text: root.selectedDayInfo ? root.selectedDayInfo.full : ""
            font.family: UserInterface.textFont
            font.pixelSize: root.labelFontSize
            font.weight: Font.DemiBold
            color: Theme.text
            elide: Text.ElideRight
          }

          InteractiveSurface {
            visible: root.selectedDayInfo && root.selectedDayInfo.notes.length >= 2
            Layout.alignment: Qt.AlignVCenter
            Layout.preferredWidth: clearNotesText.implicitWidth + root.sectionSpace
            Layout.preferredHeight: root.navButtonSize
            radius: UserInterface.baseRadius
            color: "transparent"
            hoverColor: Theme.mutedTint
            rippleColor: Theme.muted
            onClicked: {
              root.editingNoteIndex = -1;
              CalendarService.clearNotes(root.selectedDayKey);
            }

            Text {
              id: clearNotesText
              anchors.centerIn: parent
              text: "Clear"
              font.family: UserInterface.textFont
              font.pixelSize: root.subLabelFontSize
              font.weight: Font.Medium
              color: Theme.muted
            }
          }

          Text {
            text: root.selectedDayInfo ? root.selectedDayInfo.relative : ""
            font.family: UserInterface.textFont
            font.pixelSize: root.subLabelFontSize
            font.weight: Font.DemiBold
            color: Theme.primary
          }

          IconButton {
            Layout.preferredWidth: root.navButtonSize
            Layout.preferredHeight: root.navButtonSize
            Layout.alignment: Qt.AlignVCenter
            winW: root.winW
            winH: root.winH
            icon: root.noteComposerOpen ? "close" : "add"
            active: root.noteComposerOpen
            buttonSize: root.navButtonSize
            iconSize: root.labelFontSize
            backgroundColor: Theme.overlayBackdrop
            inactiveHoverColor: Theme.subtleTint
            onClicked: {
              root.noteComposerOpen = !root.noteComposerOpen;
              if (root.noteComposerOpen)
                Qt.callLater(() => noteInput.forceActiveFocus());
              else
                root.forceActiveFocus();
            }
          }
        }

        RowLayout {
          visible: CalendarService.nextHolidayInfo !== null && (!root.selectedDayInfo || root.selectedDayInfo.holidays.length === 0)
          Layout.fillWidth: true
          spacing: root.gutterSpace * 1.5

          Text {
            text: "event"
            font.family: UserInterface.iconFont
            font.pixelSize: root.subLabelFontSize
            color: Theme.muted
          }

          Text {
            Layout.fillWidth: true
            text: CalendarService.nextHolidayInfo ? ("Next: " + CalendarService.nextHolidayInfo.label) : ""
            font.family: UserInterface.textFont
            font.pixelSize: root.subLabelFontSize
            color: Theme.muted
            elide: Text.ElideRight
          }
        }

        Flow {
          visible: root.selectedDayInfo && root.selectedDayInfo.holidays.length > 0
          Layout.fillWidth: true
          spacing: root.gutterSpace * 2

          Repeater {
            model: root.selectedDayInfo ? root.selectedDayInfo.holidays : []

            delegate: Rectangle {
              required property string modelData
              radius: UserInterface.baseRadius
              color: Theme.primaryTint
              width: Math.min(parent.width, holidayText.implicitWidth + root.sectionSpace * 2)
              height: holidayText.implicitHeight + root.gutterSpace * 2

              Text {
                id: holidayText
                anchors.centerIn: parent
                width: Math.min(implicitWidth, parent.width - root.sectionSpace * 2)
                text: modelData
                font.family: UserInterface.textFont
                font.pixelSize: root.subLabelFontSize
                font.weight: Font.DemiBold
                color: Theme.primary
                elide: Text.ElideRight
              }
            }
          }
        }

        AnimatedListView {
          id: notesList
          Layout.fillWidth: true
          Layout.preferredHeight: contentHeight
          visible: notesModel.count > 0 || contentHeight > 0
          interactive: false
          spacing: root.gutterSpace * 2
          animationsEnabled: CalendarService.isOpen

          property string boundDayKey: root.selectedDayKey
          property var boundNotes: root.selectedDayInfo ? root.selectedDayInfo.notes : []

          function syncModel(): void {
            const list = boundNotes || [];
            if (notesList.boundDayKey !== notesList.lastDayKey) {
              notesList.lastDayKey = notesList.boundDayKey;
              notesModel.clear();
              for (let i = 0; i < list.length; i++)
                notesModel.append({ text: list[i] });
              return;
            }
            if (list.length === notesModel.count) {
              for (let i = 0; i < list.length; i++) {
                if (notesModel.get(i).text !== list[i])
                  notesModel.setProperty(i, "text", list[i]);
              }
              return;
            }
            if (list.length === notesModel.count + 1) {
              notesModel.append({ text: list[list.length - 1] });
              return;
            }
            if (list.length === notesModel.count - 1) {
              for (let i = 0; i < notesModel.count; i++) {
                if (i >= list.length || notesModel.get(i).text !== list[i]) {
                  notesModel.remove(i);
                  return;
                }
              }
            }
            notesModel.clear();
            for (let i = 0; i < list.length; i++)
              notesModel.append({ text: list[i] });
          }

          property string lastDayKey: ""
          onBoundDayKeyChanged: syncModel()
          onBoundNotesChanged: syncModel()
          Component.onCompleted: syncModel()

          Behavior on Layout.preferredHeight {
            enabled: notesList.animationsReady
            SpatialAnimation {
              duration: Motion.durationShort
            }
          }

          model: ListModel {
            id: notesModel
          }

          delegate: Rectangle {
            id: noteRow
            required property string text
            required property int index
            readonly property bool isEditing: root.editingNoteIndex === noteRow.index

            width: notesList.width
            height: Math.max(root.composerHeight, (isEditing ? editNoteInput.implicitHeight : noteText.implicitHeight) + root.sectionSpace * 2)
            radius: UserInterface.baseRadius
            color: isEditing ? Theme.primaryTint : "transparent"

            HoverHandler {
              id: noteHover
            }

            Surface {
              showResting: false
              radius: noteRow.radius
              surfaceColor: Theme.subtleTint
              hovered: !noteRow.isEditing && noteHover.hovered
              pressedScale: 1.0
            }

            RowLayout {
              anchors {
                left: parent.left
                right: parent.right
                verticalCenter: parent.verticalCenter
                leftMargin: root.gutterSpace * 2
                rightMargin: root.gutterSpace
              }
              spacing: root.gutterSpace * 2

              Text {
                Layout.alignment: Qt.AlignVCenter
                text: "notes"
                font.family: UserInterface.iconFont
                font.pixelSize: root.labelFontSize
                color: noteRow.isEditing ? Theme.primary : Theme.muted
              }

              Text {
                id: noteText
                visible: !noteRow.isEditing
                Layout.fillWidth: true
                text: noteRow.text
                font.family: UserInterface.textFont
                font.pixelSize: root.subLabelFontSize
                font.weight: Font.Medium
                color: Theme.text
                wrapMode: Text.WordWrap

                MouseArea {
                  anchors.fill: parent
                  cursorShape: Qt.PointingHandCursor
                  onClicked: {
                    root.editingNoteIndex = noteRow.index;
                    editNoteInput.text = noteRow.text;
                    Qt.callLater(() => editNoteInput.forceActiveFocus());
                  }
                }
              }

              TextInput {
                id: editNoteInput
                visible: noteRow.isEditing
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                font.family: UserInterface.textFont
                font.pixelSize: root.subLabelFontSize
                font.weight: Font.Medium
                color: Theme.text
                selectByMouse: true
                clip: true
                onActiveFocusChanged: {
                  calendarModal.hasActiveNoteInput = activeFocus || noteInput.activeFocus;
                }
                onAccepted: {
                  CalendarService.updateNote(root.selectedDayKey, noteRow.index, text);
                  root.editingNoteIndex = -1;
                  root.forceActiveFocus();
                }
                Keys.onEscapePressed: event => {
                  root.editingNoteIndex = -1;
                  root.forceActiveFocus();
                  event.accepted = true;
                }

                MouseArea {
                  anchors.fill: parent
                  acceptedButtons: Qt.NoButton
                  cursorShape: Qt.IBeamCursor
                }
              }

              IconButton {
                Layout.preferredWidth: root.navButtonSize
                Layout.preferredHeight: root.navButtonSize
                Layout.alignment: Qt.AlignVCenter
                winW: root.winW
                winH: root.winH
                icon: noteRow.isEditing ? "check" : "close"
                active: noteRow.isEditing
                buttonSize: root.navButtonSize
                iconSize: root.subLabelFontSize
                radius: UserInterface.baseRadius
                backgroundColor: "transparent"
                inactiveHoverColor: Theme.mutedTint
                iconColor: Theme.muted
                opacity: (noteHover.hovered || noteRow.isEditing) ? 1.0 : 0.0
                interactive: noteHover.hovered || noteRow.isEditing
                onClicked: {
                  if (noteRow.isEditing) {
                    CalendarService.updateNote(root.selectedDayKey, noteRow.index, editNoteInput.text);
                    root.editingNoteIndex = -1;
                    root.forceActiveFocus();
                  } else {
                    if (root.editingNoteIndex === noteRow.index)
                      root.editingNoteIndex = -1;
                    CalendarService.removeNote(root.selectedDayKey, noteRow.index);
                  }
                }

                Behavior on opacity {
                  EffectAnimation {
                    duration: Motion.durationMicro
                  }
                }
              }
            }
          }
        }

        Rectangle {
          id: noteComposer
          Layout.fillWidth: true
          Layout.preferredHeight: root.noteComposerOpen ? root.composerHeight : 0
          visible: opacity > 0.01
          opacity: root.noteComposerOpen ? 1.0 : 0.0
          radius: UserInterface.baseRadius
          color: Theme.overlayBackdrop
          clip: true

          Behavior on Layout.preferredHeight {
            SpatialAnimation {
              duration: Motion.durationShort
            }
          }

          Behavior on opacity {
            EffectAnimation {
              duration: Motion.durationShort
            }
          }

          RowLayout {
            anchors {
              fill: parent
              leftMargin: root.sectionSpace
              rightMargin: root.gutterSpace
            }
            spacing: root.gutterSpace * 2

            Text {
              text: "edit_note"
              font.family: UserInterface.iconFont
              font.pixelSize: root.labelFontSize
              color: noteInput.activeFocus ? Theme.primary : Theme.muted
            }

            TextInput {
              id: noteInput
              Layout.fillWidth: true
              Layout.alignment: Qt.AlignVCenter
              font.family: UserInterface.textFont
              font.pixelSize: root.subLabelFontSize
              color: Theme.text
              selectByMouse: true
              clip: true
              onActiveFocusChanged: {
                calendarModal.hasActiveNoteInput = activeFocus || root.editingNoteIndex >= 0;
              }
              Keys.onEscapePressed: event => {
                root.noteComposerOpen = false;
                root.forceActiveFocus();
                event.accepted = true;
              }

              MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.NoButton
                cursorShape: Qt.IBeamCursor
              }
              onAccepted: {
                if (text.trim().length > 0 && root.selectedDayKey.length > 0) {
                  CalendarService.addNote(root.selectedDayKey, text);
                  text = "";
                  root.noteComposerOpen = false;
                  root.forceActiveFocus();
                }
              }

              Text {
                anchors.fill: parent
                verticalAlignment: Text.AlignVCenter
                visible: noteInput.text.length === 0
                text: "Add a note..."
                font.family: UserInterface.textFont
                font.pixelSize: root.subLabelFontSize
                color: Theme.muted
              }
            }

            IconButton {
              Layout.preferredWidth: root.navButtonSize
              Layout.preferredHeight: root.navButtonSize
              Layout.alignment: Qt.AlignVCenter
              winW: root.winW
              winH: root.winH
              icon: "arrow_upward"
              active: noteInput.text.trim().length > 0
              buttonSize: root.navButtonSize
              iconSize: root.labelFontSize
              backgroundColor: Theme.surfaceBackdrop
              inactiveHoverColor: Theme.subtleTint
              iconColor: Theme.muted
              interactive: noteInput.text.trim().length > 0
              opacity: interactive ? 1.0 : 0.55

              Behavior on opacity {
                EffectAnimation {
                  duration: Motion.durationMicro
                }
              }

              onClicked: {
                CalendarService.addNote(root.selectedDayKey, noteInput.text);
                noteInput.text = "";
                root.noteComposerOpen = false;
                root.forceActiveFocus();
              }
            }
          }
        }
      }
    }
  }
}
