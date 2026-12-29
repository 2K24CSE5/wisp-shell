pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.configs
import qs.services

Singleton {
  id: root

  property bool isOpen: false
  property rect anchorRect: Qt.rect(0, 0, 0, 0)
  readonly property date now: clock.date ? clock.date : new Date()

  readonly property int hours24: now.getHours()
  readonly property int hours12: {
    const h = hours24 % 12;
    return h === 0 ? 12 : h;
  }
  readonly property string minutes: String(now.getMinutes()).padStart(2, "0")
  readonly property string seconds: String(now.getSeconds()).padStart(2, "0")
  readonly property string period: hours24 >= 12 ? "PM" : "AM"
  readonly property string timeText: Config.clock24Hour ? (String(hours24).padStart(2, "0") + ":" + minutes) : (hours12 + ":" + minutes)
  readonly property string fullTimeText: Config.clock24Hour ? timeText : (timeText + " " + period)
  readonly property string clockText: Config.clock24Hour ? (String(hours24).padStart(2, "0") + ":" + minutes) : (String(hours12).padStart(2, "0") + ":" + minutes + " " + period)

  readonly property string weekdayText: Qt.formatDate(now, "dddd")
  readonly property string dayMonthText: Qt.formatDate(now, "d MMMM")
  readonly property string shortWeekdayText: Qt.formatDate(now, "ddd")
  readonly property string shortDayMonthText: Qt.formatDate(now, "d MMM")
  readonly property string dateText: Qt.formatDate(now, "ddd, MMM d")
  readonly property string shortDateText: Qt.formatDate(now, "MMM d")
  readonly property string fullDateText: Qt.formatDate(now, "dddd, MMMM d, yyyy")

  readonly property int currentYear: now.getFullYear()
  readonly property int currentMonth: now.getMonth()
  readonly property int currentDay: now.getDate()

  property int viewYear: new Date().getFullYear()
  property int viewMonth: new Date().getMonth()

  readonly property bool viewingCurrentMonth: viewYear === currentYear && viewMonth === currentMonth
  readonly property string monthYearText: Qt.formatDate(new Date(viewYear, viewMonth, 1), "MMMM yyyy")

  readonly property var calendarDays: {
    const firstDay = new Date(viewYear, viewMonth, 1);
    const startWeekday = firstDay.getDay();
    const daysInMonth = new Date(viewYear, viewMonth + 1, 0).getDate();
    const daysInPrevMonth = new Date(viewYear, viewMonth, 0).getDate();
    const cells = [];

    const prevDate = new Date(viewYear, viewMonth - 1, 1);
    const nextDate = new Date(viewYear, viewMonth + 1, 1);

    for (let i = startWeekday - 1; i >= 0; i--) {
      cells.push({
        day: daysInPrevMonth - i,
        month: prevDate.getMonth(),
        year: prevDate.getFullYear(),
        inMonth: false,
        isToday: false
      });
    }

    for (let d = 1; d <= daysInMonth; d++) {
      cells.push({
        day: d,
        month: viewMonth,
        year: viewYear,
        inMonth: true,
        isToday: viewingCurrentMonth && d === currentDay
      });
    }

    const trailing = 42 - cells.length;
    for (let t = 1; t <= trailing; t++) {
      cells.push({
        day: t,
        month: nextDate.getMonth(),
        year: nextDate.getFullYear(),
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
    viewYear = currentYear;
    viewMonth = currentMonth;
  }

  function open(): void {
    anchorRect = Qt.rect(0, 0, 0, 0);
    goToToday();
    isOpen = true;
  }

  function close(): void {
    isOpen = false;
  }

  function toggle(): void {
    isOpen ? close() : open();
  }

  function toggleFromWidget(rect): void {
    if (isOpen) {
      close();
    } else {
      anchorRect = rect;
      goToToday();
      isOpen = true;
    }
  }

  Connections {
    target: NiriService
    function onOverviewOpenChanged() {
      if (root.isOpen)
        root.close();
    }
  }

  SystemClock {
    id: clock
    precision: root.isOpen ? SystemClock.Seconds : SystemClock.Minutes
  }

  IpcHandler {
    target: "calendar"

    function open(): void {
      root.open();
    }

    function close(): void {
      root.close();
    }

    function toggle(): void {
      root.toggle();
    }
  }
}
