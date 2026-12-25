pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
  id: root

  property bool isOpen: false
  property date now: new Date()

  readonly property int hours24: now.getHours()
  readonly property int hours12: {
    const h = hours24 % 12;
    return h === 0 ? 12 : h;
  }
  readonly property string minutes: String(now.getMinutes()).padStart(2, "0")
  readonly property string seconds: String(now.getSeconds()).padStart(2, "0")
  readonly property string period: hours24 >= 12 ? "PM" : "AM"
  readonly property string timeText: hours12 + ":" + minutes
  readonly property string fullTimeText: timeText + " " + period
  readonly property string clockText: String(hours12).padStart(2, "0") + ":" + minutes + " " + period

  readonly property string weekdayText: Qt.formatDate(now, "ddd").toUpperCase()
  readonly property string dayMonthText: Qt.formatDate(now, "d MMM")
  readonly property string dateText: Qt.formatDate(now, "ddd, MMM d")
  readonly property string shortDateText: Qt.formatDate(now, "MMM d")
  readonly property string fullDateText: Qt.formatDate(now, "dddd, MMMM d, yyyy")

  readonly property int currentYear: now.getFullYear()
  readonly property int currentMonth: now.getMonth()
  readonly property int currentDay: now.getDate()

  function open(): void {
    isOpen = true;
  }

  function close(): void {
    isOpen = false;
  }

  function toggle(): void {
    isOpen ? close() : open();
  }

  Timer {
    interval: 1000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: root.now = new Date()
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
