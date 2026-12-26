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
  property bool isLaunching: false
  property string searchQuery: ""
  property int selectedIndex: 0
  property var filteredApps: []
  property var allApps: []
  property var pendingApp: null
  property int lastPointerX: -1
  property int lastPointerY: -1
  property int launchDelay: 0
  property int activationSeq: 0
  property int activatedIndex: -1
  readonly property int columns: Config.launcherLayout === "grid" ? Config.launcherColumns : 1

  readonly property int resultCount: filteredApps.length
  readonly property bool hasQuery: searchQuery.length > 0
  readonly property bool hasResults: filteredApps.length > 0
  readonly property bool hasSelection: selectedIndex >= 0 && selectedIndex < filteredApps.length

  signal scrollToSelected(int index)
  signal focusRequested

  Component.onCompleted: {
    refreshApps();
    filterApps();
  }

  Connections {
    target: DesktopEntries.applications

    function onValuesChanged() {
      root.refreshApps();
      if (!root.isLaunching)
        root.filterApps();
    }
  }

  Timer {
    id: launchTimer
    interval: root.launchDelay
    onTriggered: {
      const entry = root.pendingApp;
      root.pendingApp = null;
      root.launchItem(entry);
    }
  }

  function open() {
    cancelPendingLaunch();
    isLaunching = false;
    activatedIndex = -1;
    searchQuery = "";
    lastPointerX = -1;
    lastPointerY = -1;
    filterApps();
    isOpen = true;
    scrollToSelected(0);
    focusRequested();
  }

  function close() {
    cancelPendingLaunch();
    isOpen = false;
    isLaunching = false;
    activatedIndex = -1;
  }

  function toggle() {
    if (isOpen) {
      close();
    } else {
      anchorRect = Qt.rect(0, 0, 0, 0);
      open();
    }
  }

  function toggleFromWidget(rect) {
    if (isOpen) {
      close();
    } else {
      anchorRect = rect;
      open();
    }
  }

  Connections {
    target: NiriService
    function onOverviewOpenChanged() {
      if (!NiriService.overviewOpen && root.isOpen)
        root.close();
    }
  }

  function updateSearch(query) {
    if (!isLaunching && searchQuery !== query)
      searchQuery = query;
  }

  function clearSearchAndFocus() {
    if (isLaunching)
      return;
    searchQuery = "";
    selectedIndex = 0;
    scrollToSelected(0);
    focusRequested();
  }

  onSearchQueryChanged: {
    if (!isOpen || isLaunching)
      return;
    filterApps();
    scrollToSelected(0);
  }

  function formatIconSource(icon) {
    const trimmed = typeof icon === "string" ? icon.trim() : "";
    if (!trimmed)
      return "";
    if (trimmed.startsWith("file://") || trimmed.startsWith("image://"))
      return trimmed;
    if (trimmed.startsWith("/"))
      return "file://" + trimmed;
    return Quickshell.iconPath(trimmed, true);
  }

  function buildAppRow(entry) {
    const title = typeof entry.name === "string" && entry.name.length > 0 ? entry.name : "Unknown";
    const keywords = Array.isArray(entry.keywords) ? entry.keywords.join(" ") : "";
    const execText = typeof entry.execString === "string" ? entry.execString : (Array.isArray(entry.command) ? entry.command.join(" ") : "");
    const searchExtra = ((entry.id || "") + " " + execText + " " + (entry.genericName || "") + " " + (entry.comment || "") + " " + keywords).toLowerCase();

    return {
      app: entry,
      title: title,
      iconSource: formatIconSource(entry.icon),
      nameLower: title.toLowerCase(),
      extraLower: searchExtra
    };
  }

  function refreshApps() {
    const entries = DesktopEntries.applications.values;
    const rows = [];

    for (let i = 0; i < entries.length; i++) {
      const entry = entries[i];
      if (!entry || entry.noDisplay)
        continue;
      rows.push(buildAppRow(entry));
    }

    rows.sort((a, b) => a.title.localeCompare(b.title));
    allApps = rows;
  }

  function fuzzyScore(text, query) {
    const tLen = text.length;
    const qLen = query.length;
    if (qLen === 0)
      return 0;
    if (qLen > tLen)
      return -1;
    if (text === query)
      return 10000;
    if (text.startsWith(query))
      return 5000 - (tLen - qLen);

    const subIdx = text.indexOf(query);
    if (subIdx !== -1) {
      const prev = subIdx > 0 ? text[subIdx - 1] : " ";
      const wordBonus = (prev === " " || prev === "-" || prev === "_") ? 1200 : 0;
      return 2500 + wordBonus - subIdx * 2 - (tLen - qLen);
    }

    let score = 0;
    let tIdx = 0;
    let qIdx = 0;
    let consecutive = 0;
    let firstMatch = -1;

    while (tIdx < tLen && qIdx < qLen) {
      if (text[tIdx] === query[qIdx]) {
        if (firstMatch === -1)
          firstMatch = tIdx;
        const prev = tIdx > 0 ? text[tIdx - 1] : " ";
        const isBoundary = tIdx === 0 || prev === " " || prev === "-" || prev === "_";
        score += 10 + (isBoundary ? 30 : 0) + consecutive * 15;
        consecutive += 1;
        qIdx += 1;
      } else {
        consecutive = 0;
      }
      tIdx += 1;
    }

    if (qIdx !== qLen)
      return -1;

    return score - firstMatch * 2 - (tLen - qLen);
  }

  function usageCount(appId) {
    const usage = (Config.launcherUsage && typeof Config.launcherUsage === "object") ? Config.launcherUsage : {};
    return (typeof usage[appId] === "number" && usage[appId] > 0) ? usage[appId] : 0;
  }

  function recordLaunch(app) {
    if (!app || !app.id)
      return;
    const existing = (Config.launcherUsage && typeof Config.launcherUsage === "object") ? Config.launcherUsage : {};
    const next = Object.assign({}, existing);
    next[app.id] = usageCount(app.id) + 1;
    Config.saveSettings({
      launcherUsage: next
    });
  }

  function evaluateMath(raw) {
    if (!Config.launcherCalculator)
      return null;
    const expr = raw.trim();
    if (expr.length === 0 || !/^[0-9+\-*/().%\s]+$/.test(expr) || !/[+\-*/%]/.test(expr))
      return null;
    try {
      const value = Function("return (" + expr + ")")();
      if (typeof value !== "number" || !Number.isFinite(value))
        return null;
      return String(Math.round(value * 1e10) / 1e10);
    } catch (e) {
      return null;
    }
  }

  function filterApps() {
    const rawQuery = searchQuery.trim();
    const query = rawQuery.toLowerCase();

    if (Config.launcherShellCommands && rawQuery.startsWith(">")) {
      const cmd = rawQuery.slice(1).trim();
      if (cmd.length > 0) {
        filteredApps = [
          {
            app: null,
            kind: "shell",
            commandText: cmd,
            title: cmd,
            iconSource: "",
            fallbackIcon: "terminal"
          }
        ];
        selectedIndex = 0;
        return;
      }
      filteredApps = [];
      selectedIndex = -1;
      return;
    }

    const extraResults = [];
    const calcResult = evaluateMath(rawQuery);
    if (calcResult !== null) {
      extraResults.push({
        app: null,
        kind: "calc",
        copyText: calcResult,
        title: "= " + calcResult,
        iconSource: "",
        fallbackIcon: "calculate"
      });
    }

    if (!query) {
      const sorted = allApps.slice();
      sorted.sort((a, b) => {
        if (Config.launcherSortByRecent) {
          const ua = usageCount(a.app ? a.app.id : "");
          const ub = usageCount(b.app ? b.app.id : "");
          if (ub !== ua)
            return ub - ua;
        }
        return a.title.localeCompare(b.title);
      });
      filteredApps = extraResults.concat(sorted);
      selectedIndex = filteredApps.length > 0 ? 0 : -1;
      return;
    }

    const scored = [];
    for (let i = 0; i < allApps.length; i++) {
      const item = allApps[i];
      let score = fuzzyScore(item.nameLower, query);
      if (score < 0 && item.extraLower.length > 0) {
        const extraScore = fuzzyScore(item.extraLower, query);
        if (extraScore >= 0)
          score = Math.round(extraScore * 0.25);
      }
      if (score >= 0) {
        const boost = Config.launcherSortByRecent ? Math.min(200, usageCount(item.app ? item.app.id : "") * 10) : 0;
        scored.push({
          item: item,
          score: score + boost
        });
      }
    }

    scored.sort((a, b) => (b.score !== a.score) ? (b.score - a.score) : a.item.title.localeCompare(b.item.title));
    const results = extraResults.slice();
    for (let i = 0; i < scored.length; i++)
      results.push(scored[i].item);

    filteredApps = results;
    selectedIndex = filteredApps.length > 0 ? 0 : -1;
  }

  function handleKeyEvent(event) {
    if (isLaunching)
      return;

    switch (event.key) {
    case Qt.Key_Right:
      moveSelection(1);
      break;
    case Qt.Key_Left:
      moveSelection(-1);
      break;
    case Qt.Key_Down:
      moveSelection(columns);
      break;
    case Qt.Key_Up:
      moveSelection(-columns);
      break;
    case Qt.Key_Return:
    case Qt.Key_Enter:
      activateSelected();
      break;
    case Qt.Key_Escape:
      close();
      break;
    default:
      return;
    }

    event.accepted = true;
  }

  function moveSelection(step) {
    const count = filteredApps.length;
    if (count === 0)
      return;
    selectedIndex = (selectedIndex + step + count) % count;
    scrollToSelected(selectedIndex);
  }

  function handlePointerMove(index, windowX, windowY) {
    if (isLaunching)
      return;

    const x = Math.round(windowX);
    const y = Math.round(windowY);
    const pointerMoved = lastPointerX >= 0 && (Math.abs(x - lastPointerX) > 1 || Math.abs(y - lastPointerY) > 1);
    lastPointerX = x;
    lastPointerY = y;

    if (pointerMoved && index !== selectedIndex)
      selectedIndex = index;
  }

  function activateSelected() {
    if (isLaunching || launchTimer.running || !hasSelection)
      return;
    pendingApp = filteredApps[selectedIndex];
    activatedIndex = selectedIndex;
    activationSeq += 1;
    launchTimer.restart();
  }

  function cancelPendingLaunch() {
    launchTimer.stop();
    pendingApp = null;
  }

  function launchItem(entry) {
    if (!entry || isLaunching)
      return;
    if (entry.kind === "shell" && entry.commandText) {
      isLaunching = true;
      const wrapped = entry.commandText + '; status=$?; echo; printf "Exited (%s). Press Enter to close..." "$status"; read -r ans';
      Quickshell.execDetached(["sh", "-c", 'for t in "$TERMINAL" ghostty kitty alacritty foot wezterm ptyxis gnome-terminal konsole xterm; do [ -n "$t" ] && command -v "$t" >/dev/null 2>&1 && exec "$t" -e sh -c "$1"; done; exec sh -c "$1"', "sh", wrapped]);
      isOpen = false;
      return;
    }
    if (entry.kind === "calc" && entry.copyText !== undefined) {
      isLaunching = true;
      Quickshell.execDetached(["wl-copy", entry.copyText]);
      isOpen = false;
      return;
    }
    if (entry.app)
      launchApp(entry.app);
    else
      launchApp(entry);
  }

  function launchApp(app) {
    if (!app || isLaunching)
      return;
    isLaunching = true;
    recordLaunch(app);
    app.execute();
    isOpen = false;
  }

  property IpcHandler launcherIpc: IpcHandler {
    target: "launcher"

    function toggle(): void {
      root.toggle();
    }

    function open(): void {
      root.open();
    }

    function close(): void {
      root.close();
    }

    function search(query: string): void {
      if (!root.isOpen)
        root.open();
      root.updateSearch(query);
    }
  }
}
