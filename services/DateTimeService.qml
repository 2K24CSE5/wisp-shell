pragma Singleton
import QtQuick
import Quickshell

Singleton {
  id: root

  property date now: new Date()

  readonly property int hours24: now.getHours()
  readonly property int hours12: {
    const h = hours24 % 12;
    return h === 0 ? 12 : h;
  }
  readonly property string minutes: String(now.getMinutes()).padStart(2, "0")
  readonly property string period: hours24 >= 12 ? "PM" : "AM"
  readonly property string timeText: hours12 + ":" + minutes
  readonly property string fullTimeText: timeText + " " + period
  readonly property string clockText: String(hours12).padStart(2, "0") + ":" + minutes + " " + period

  readonly property string weekdayText: Qt.formatDate(now, "ddd").toUpperCase()
  readonly property string dayMonthText: Qt.formatDate(now, "d MMM")
  readonly property string dateText: Qt.formatDate(now, "ddd, MMM d")
  readonly property string shortDateText: Qt.formatDate(now, "MMM d")

  Timer {
    interval: 1000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: root.now = new Date()
  }
}
