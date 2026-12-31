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

  property var notesByDate: ({})
  property var holidaysByDate: ({})
  readonly property string notesFilePath: Directory.cacheDir + "/calendar-notes.json"
  readonly property string notesFileUrl: Directory.ready ? Directory.toFileUrl(notesFilePath) : ""
  property bool ntpEnabled: true
  property string ntpError: ""

  readonly property var dateFormatOptions: [
    { value: "MMM d, yyyy", label: "MMM d, yyyy" },
    { value: "d MMM yyyy", label: "d MMM yyyy" },
    { value: "yyyy-MM-dd", label: "yyyy-MM-dd" }
  ]

  function formattedDate(dateObj): string {
    return Qt.formatDate(dateObj, Config.dateFormat || "MMM d, yyyy");
  }

  function refreshNtpStatus(): void {
    if (!ntpCheckProc.running && !ntpSetProc.running)
      ntpCheckProc.running = true;
  }

  function refreshSystemTimeInfo(): void {
    refreshNtpStatus();
    if (!tzCountryProc.running && !tzSetProc.running)
      tzCountryProc.running = true;
  }

  function setNtpEnabled(enabled: bool): void {
    if (ntpSetProc.running)
      return;
    ntpError = "";
    ntpSetProc.previousEnabled = root.ntpEnabled;
    ntpSetProc.pendingEnabled = enabled;
    root.ntpEnabled = enabled;
    ModalService.beginFocusSuppress();
    ntpSetProc.command = ["timedatectl", "set-ntp", enabled ? "true" : "false"];
    ntpSetProc.running = true;
  }

  property string timezoneCountryCode: ""
  property string currentTimezone: ""
  property var allSystemTimezones: []
  property string timezoneError: ""

  function loadSystemTimezones(): void {
    if (allSystemTimezones.length > 0 || tzListProc.running)
      return;
    tzListProc.running = true;
  }

  function setSystemTimezone(tz: string): void {
    const trimmed = String(tz || "").trim();
    if (!trimmed || trimmed === currentTimezone || tzSetProc.running)
      return;
    timezoneError = "";
    tzSetProc.pendingTz = trimmed;
    ModalService.beginFocusSuppress();
    tzSetProc.command = ["timedatectl", "set-timezone", trimmed];
    tzSetProc.running = true;
  }

  function detectAutoTimezone(): void {
    if (!Config.calendarAutoTimezone || autoTzProc.running)
      return;
    timezoneError = "";
    autoTzProc.running = true;
  }

  readonly property string detectedHolidayCountry: {
    let code = timezoneCountryCode;
    if (!code) {
      let loc = "";
      try {
        loc = Qt.locale().name || Intl.DateTimeFormat().resolvedOptions().locale || "";
      } catch (e) {
        loc = "";
      }
      const m = /[_-]([A-Za-z]{2})\b/.exec(loc);
      code = m ? m[1].toLowerCase() : "pk";
    }
    const map = {
      us: "usa",
      gb: "uk",
      ca: "canadian",
      au: "australian",
      de: "german",
      fr: "french",
      in: "indian",
      jp: "japanese",
      sa: "saudiarabian"
    };
    return map[code] || code;
  }

  readonly property string customHolidaySource: String(Config.calendarHolidaySource || "").trim()
  readonly property bool usingLocalHolidayFile: customHolidaySource.length > 0 && !/^https?:\/\//i.test(customHolidaySource)
  readonly property string resolvedHolidaySource: customHolidaySource.length > 0
    ? customHolidaySource
    : ("https://calendar.google.com/calendar/ical/en." + encodeURIComponent(detectedHolidayCountry) + "%23holiday%40group.v.calendar.google.com/public/basic.ics")
  readonly property string holidayCacheKey: resolvedHolidaySource.replace(/[^A-Za-z0-9]+/g, "_").slice(-48)
  readonly property string holidaysCachePath: Directory.cacheDir + "/calendar-holidays-" + holidayCacheKey + ".json"
  readonly property string holidaysCacheUrl: Directory.ready ? Directory.toFileUrl(holidaysCachePath) : ""

  function holidaysFor(key: string): var {
    if (!Config.calendarShowHolidays || !key || !holidaysByDate || !Array.isArray(holidaysByDate[key]))
      return [];
    return holidaysByDate[key];
  }

  function hasHoliday(year: int, month: int, day: int): bool {
    if (!Config.calendarShowHolidays)
      return false;
    return holidaysFor(dateKey(year, month, day)).length > 0;
  }

  function parseIcsHolidays(rawText: string): var {
    const unfolded = String(rawText || "").replace(/\r\n[ \t]/g, "").replace(/\n[ \t]/g, "");
    const lines = unfolded.split(/\r?\n/);
    const map = {};
    let inEvent = false;
    let curDate = "";
    let curSummary = "";
    for (let i = 0; i < lines.length; i++) {
      const line = lines[i];
      if (line === "BEGIN:VEVENT") {
        inEvent = true;
        curDate = "";
        curSummary = "";
      } else if (line === "END:VEVENT") {
        if (inEvent && curDate.length === 10 && curSummary.length > 0) {
          if (!map[curDate])
            map[curDate] = [];
          if (map[curDate].indexOf(curSummary) === -1)
            map[curDate].push(curSummary);
        }
        inEvent = false;
      } else if (inEvent) {
        if (line.startsWith("DTSTART")) {
          const colon = line.indexOf(":");
          if (colon !== -1) {
            const val = line.slice(colon + 1).trim();
            const m = /^(\d{4})(\d{2})(\d{2})/.exec(val);
            if (m)
              curDate = m[1] + "-" + m[2] + "-" + m[3];
          }
        } else if (line.startsWith("SUMMARY")) {
          const colon = line.indexOf(":");
          if (colon !== -1) {
            curSummary = line.slice(colon + 1)
              .replace(/\\n/g, " ")
              .replace(/\\,/g, ",")
              .replace(/\\;/g, ";")
              .replace(/\\\\/g, "\\")
              .trim();
          }
        }
      }
    }
    return map;
  }

  function ensureHolidaysLoaded(): void {
    if (!Config.calendarShowHolidays || !Directory.ready)
      return;
    if (Directory.hasValidFileViewPath(holidaysFile)) {
      holidaysFile.reload();
      const cached = holidaysFile.text().trim();
      if (cached.length > 2)
        return;
    }
    fetchHolidays();
  }

  function fetchHolidays(): void {
    if (!Config.calendarShowHolidays || holidaysFetchProc.running)
      return;
    holidaysFetchProc.targetKey = root.holidayCacheKey;
    if (root.usingLocalHolidayFile) {
      const expanded = root.customHolidaySource.startsWith("~/")
        ? (Directory.homeDir + root.customHolidaySource.slice(1))
        : root.customHolidaySource;
      holidaysFetchProc.command = ["cat", expanded];
    } else {
      holidaysFetchProc.command = ["curl", "-fsSL", "--max-time", "15", root.resolvedHolidaySource];
    }
    holidaysFetchProc.running = true;
  }

  function dateKey(year: int, month: int, day: int): string {
    return String(year) + "-" + String(month + 1).padStart(2, "0") + "-" + String(day).padStart(2, "0");
  }

  function notesFor(key: string): var {
    if (!key || !notesByDate || !Array.isArray(notesByDate[key]))
      return [];
    return notesByDate[key];
  }

  function hasNotes(year: int, month: int, day: int): bool {
    const key = dateKey(year, month, day);
    return notesFor(key).length > 0;
  }

  function saveNotes(nextMap): void {
    notesByDate = nextMap;
    if (Directory.hasValidFileViewPath(notesFile))
      notesFile.setText(JSON.stringify(nextMap, null, 2) + "\n");
  }

  function addNote(key: string, rawText: string): void {
    const trimmed = String(rawText || "").trim();
    if (!key || trimmed.length === 0)
      return;
    const nextMap = Object.assign({}, notesByDate);
    const list = Array.isArray(nextMap[key]) ? nextMap[key].slice() : [];
    list.push(trimmed);
    nextMap[key] = list;
    saveNotes(nextMap);
  }

  function removeNote(key: string, idx: int): void {
    if (!key || !Array.isArray(notesByDate[key]))
      return;
    const nextMap = Object.assign({}, notesByDate);
    const list = nextMap[key].slice();
    if (idx < 0 || idx >= list.length)
      return;
    list.splice(idx, 1);
    if (list.length === 0)
      delete nextMap[key];
    else
      nextMap[key] = list;
    saveNotes(nextMap);
  }

  function updateNote(key: string, idx: int, rawText: string): void {
    const trimmed = String(rawText || "").trim();
    if (!key || !Array.isArray(notesByDate[key]))
      return;
    if (trimmed.length === 0) {
      removeNote(key, idx);
      return;
    }
    const nextMap = Object.assign({}, notesByDate);
    const list = nextMap[key].slice();
    if (idx < 0 || idx >= list.length)
      return;
    if (list[idx] === trimmed)
      return;
    list[idx] = trimmed;
    nextMap[key] = list;
    saveNotes(nextMap);
  }

  function clearNotes(key: string): void {
    if (!key || !Array.isArray(notesByDate[key]))
      return;
    const nextMap = Object.assign({}, notesByDate);
    delete nextMap[key];
    saveNotes(nextMap);
  }

  readonly property var nextHolidayInfo: {
    if (!Config.calendarShowHolidays || !holidaysByDate)
      return null;
    const today = new Date(currentYear, currentMonth, currentDay);
    const todayKey = dateKey(currentYear, currentMonth, currentDay);
    const keys = Object.keys(holidaysByDate).sort();
    for (let i = 0; i < keys.length; i++) {
      const k = keys[i];
      if (k <= todayKey)
        continue;
      const list = holidaysByDate[k];
      if (!Array.isArray(list) || list.length === 0)
        continue;
      const parts = k.split("-");
      if (parts.length !== 3)
        continue;
      const target = new Date(parseInt(parts[0], 10), parseInt(parts[1], 10) - 1, parseInt(parts[2], 10));
      const daysAway = Math.round((target - today) / 86400000);
      if (daysAway <= 0)
        continue;
      return {
        name: list[0],
        dateKey: k,
        daysAway: daysAway,
        label: list[0] + " in " + daysAway + (daysAway === 1 ? " day" : " days")
      };
    }
    return null;
  }

  function isoWeekNumber(dateObj): int {
    const tmp = new Date(Date.UTC(dateObj.getFullYear(), dateObj.getMonth(), dateObj.getDate()));
    const dayNum = tmp.getUTCDay() || 7;
    tmp.setUTCDate(tmp.getUTCDate() + 4 - dayNum);
    const yearStart = new Date(Date.UTC(tmp.getUTCFullYear(), 0, 1));
    return Math.ceil((((tmp - yearStart) / 86400000) + 1) / 7);
  }

  function relativeDayText(year: int, month: int, day: int): string {
    const today = new Date(currentYear, currentMonth, currentDay);
    const target = new Date(year, month, day);
    const diffDays = Math.round((target - today) / 86400000);
    if (diffDays === 0)
      return "Today";
    if (diffDays === 1)
      return "Tomorrow";
    if (diffDays === -1)
      return "Yesterday";
    if (diffDays > 1)
      return "In " + diffDays + " days";
    return Math.abs(diffDays) + " days ago";
  }

  readonly property var calendarDays: {
    const firstDay = new Date(viewYear, viewMonth, 1);
    const rawWeekday = firstDay.getDay();
    const startWeekday = Config.calendarWeekStartMonday ? ((rawWeekday + 6) % 7) : rawWeekday;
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

  readonly property var calendarCells: {
    const days = calendarDays;
    if (!Config.calendarShowWeekNumbers)
      return days;
    const out = [];
    for (let i = 0; i < days.length; i++) {
      if (i % 7 === 0) {
        const ref = days[Math.min(i + 3, days.length - 1)];
        out.push({
          isWeekNum: true,
          week: isoWeekNumber(new Date(ref.year, ref.month, ref.day))
        });
      }
      out.push(days[i]);
    }
    return out;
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

  FileView {
    id: notesFile
    printErrors: false
    path: root.notesFileUrl
    onLoaded: {
      const raw = notesFile.text().trim();
      if (!raw)
        return;
      try {
        const parsed = JSON.parse(raw);
        if (parsed && typeof parsed === "object" && !Array.isArray(parsed))
          root.notesByDate = parsed;
      } catch (e) {}
    }
  }

  FileView {
    id: holidaysFile
    printErrors: false
    path: root.holidaysCacheUrl
    onLoaded: {
      const raw = holidaysFile.text().trim();
      if (!raw) {
        if (Config.calendarShowHolidays)
          root.fetchHolidays();
        return;
      }
      try {
        const parsed = JSON.parse(raw);
        if (parsed && typeof parsed === "object" && !Array.isArray(parsed)) {
          root.holidaysByDate = parsed;
          if (Object.keys(parsed).length === 0 && Config.calendarShowHolidays)
            root.fetchHolidays();
        }
      } catch (e) {
        if (Config.calendarShowHolidays)
          root.fetchHolidays();
      }
    }
    onLoadFailed: {
      if (Config.calendarShowHolidays)
        root.fetchHolidays();
    }
  }

  Process {
    id: ntpCheckProc
    running: false
    command: ["timedatectl", "show", "-p", "NTP", "--value"]
    stdout: StdioCollector {
      onStreamFinished: {
        const val = text.trim().toLowerCase();
        if (val === "yes" || val === "no")
          root.ntpEnabled = val === "yes";
      }
    }
  }

  Process {
    id: ntpSetProc
    property bool previousEnabled: true
    property bool pendingEnabled: true
    running: false
    onExited: exitCode => {
      ModalService.endFocusSuppress();
      if (exitCode === 0) {
        root.ntpEnabled = ntpSetProc.pendingEnabled;
        root.ntpError = "";
      } else {
        root.ntpEnabled = ntpSetProc.previousEnabled;
        root.ntpError = "Failed to update automatic time sync";
      }
    }
  }

  Process {
    id: tzCountryProc
    running: Config.calendarShowHolidays
    command: ["sh", "-c", "tz=$(readlink -f /etc/localtime 2>/dev/null | sed 's|.*/zoneinfo/||'); cc=''; [ -n \"$tz\" ] && [ -r /usr/share/zoneinfo/zone1970.tab ] && cc=$(awk -v tz=\"$tz\" '$3 == tz { split($1, a, \",\"); print tolower(a[1]); exit }' /usr/share/zoneinfo/zone1970.tab); printf '%s|%s\\n' \"$tz\" \"$cc\""]
    stdout: StdioCollector {
      onStreamFinished: {
        const parts = text.trim().split("|");
        if (parts[0])
          root.currentTimezone = parts[0];
        const code = parts.length > 1 ? parts[1].trim() : "";
        if (/^[a-z]{2}$/.test(code)) {
          root.timezoneCountryCode = code;
          if (Config.calendarShowHolidays && root.customHolidaySource.length === 0) {
            root.holidaysByDate = ({});
            root.ensureHolidaysLoaded();
          }
        }
      }
    }
  }

  Process {
    id: tzListProc
    running: false
    command: ["timedatectl", "list-timezones"]
    stdout: StdioCollector {
      onStreamFinished: {
        const list = text.split("\n").map(line => line.trim()).filter(line => line.length > 0);
        if (list.length > 0)
          root.allSystemTimezones = list;
      }
    }
  }

  Process {
    id: autoTzProc
    running: false
    command: ["sh", "-c", "curl -fsSL --max-time 8 'https://ipwho.is/?fields=timezone.id' 2>/dev/null | sed -n 's/.*\"id\"[[:space:]]*:[[:space:]]*\"\\([^\"]*\\)\".*/\\1/p' | head -n1"]
    stdout: StdioCollector {
      onStreamFinished: {
        const tz = text.trim();
        if (/^[A-Za-z_]+\/[A-Za-z0-9_+-]+(\/[A-Za-z0-9_+-]+)?$/.test(tz)) {
          root.setSystemTimezone(tz);
        } else {
          root.timezoneError = "Could not detect time zone";
        }
      }
    }
    onExited: exitCode => {
      if (exitCode !== 0 && root.timezoneError.length === 0)
        root.timezoneError = "Could not detect time zone";
    }
  }

  Process {
    id: tzSetProc
    property string pendingTz: ""
    running: false
    onExited: exitCode => {
      ModalService.endFocusSuppress();
      if (exitCode === 0) {
        root.currentTimezone = tzSetProc.pendingTz;
        root.timezoneError = "";
        if (!tzCountryProc.running)
          tzCountryProc.running = true;
      } else {
        root.timezoneError = "Failed to change time zone";
      }
    }
  }

  Process {
    id: holidaysFetchProc
    property string targetKey: ""
    running: false
    stdout: StdioCollector {
      onStreamFinished: {
        if (holidaysFetchProc.targetKey !== root.holidayCacheKey)
          return;
        const parsed = root.parseIcsHolidays(text);
        if (Object.keys(parsed).length === 0)
          return;
        root.holidaysByDate = parsed;
        if (Directory.hasValidFileViewPath(holidaysFile))
          holidaysFile.setText(JSON.stringify(parsed) + "\n");
      }
    }
  }

  Connections {
    target: Config
    function onCalendarAutoTimezoneChanged() {
      if (Config.calendarAutoTimezone)
        root.detectAutoTimezone();
    }
    function onCalendarShowHolidaysChanged() {
      if (Config.calendarShowHolidays)
        root.ensureHolidaysLoaded();
    }
    function onCalendarHolidaySourceChanged() {
      root.holidaysByDate = ({});
      if (Config.calendarShowHolidays)
        root.ensureHolidaysLoaded();
    }
  }

  Component.onCompleted: {
    if (Directory.hasValidFileViewPath(notesFile))
      notesFile.reload();
    if (Config.calendarShowHolidays)
      root.ensureHolidaysLoaded();
  }

  Connections {
    target: Directory
    function onReadyChanged() {
      if (Directory.hasValidFileViewPath(notesFile))
        notesFile.reload();
      if (Config.calendarShowHolidays)
        root.ensureHolidaysLoaded();
    }
  }

  SystemClock {
    id: clock
    precision: (root.isOpen || LockscreenService.locked) ? SystemClock.Seconds : SystemClock.Minutes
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
