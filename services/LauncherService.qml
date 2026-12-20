pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
  id: root

  property bool isOpen: false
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

  readonly property int resultCount: filteredApps.length
  readonly property bool hasQuery: searchQuery.length > 0
  readonly property bool hasResults: filteredApps.length > 0
  readonly property bool hasSelection: selectedIndex >= 0 && selectedIndex < filteredApps.length

  signal scrollToSelected(int index)
  signal focusRequested
  signal activated(int index)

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
      const app = root.pendingApp;
      root.pendingApp = null;
      root.launchApp(app);
    }
  }

  function open() {
    cancelPendingLaunch();
    isLaunching = false;
    activatedIndex = -1;
    refreshApps();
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
    if (isOpen)
      close();
    else
      open();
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
    const subtitle = typeof entry.comment === "string" && entry.comment.length > 0 ? entry.comment : (typeof entry.genericName === "string" && entry.genericName.length > 0 ? entry.genericName : "");
    const searchExtra = ((entry.genericName || "") + "\n" + (entry.comment || "")).toLowerCase();

    return {
      app: entry,
      title: title,
      subtitle: subtitle,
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

  function filterApps() {
    const query = searchQuery.trim().toLowerCase();
    if (!query) {
      filteredApps = allApps;
      selectedIndex = filteredApps.length > 0 ? 0 : -1;
      return;
    }

    const prefixMatches = [];
    const nameMatches = [];
    const metadataMatches = [];

    for (let i = 0; i < allApps.length; i++) {
      const item = allApps[i];
      if (item.nameLower.startsWith(query))
        prefixMatches.push(item);
      else if (item.nameLower.includes(query))
        nameMatches.push(item);
      else if (item.extraLower.includes(query))
        metadataMatches.push(item);
    }

    filteredApps = prefixMatches.concat(nameMatches, metadataMatches);
    selectedIndex = filteredApps.length > 0 ? 0 : -1;
  }

  function handleKeyEvent(event) {
    if (isLaunching)
      return;

    switch (event.key) {
    case Qt.Key_Down:
      moveSelection(1);
      break;
    case Qt.Key_Up:
      moveSelection(-1);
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
    pendingApp = filteredApps[selectedIndex].app;
    activatedIndex = selectedIndex;
    activationSeq += 1;
    activated(selectedIndex);
    launchTimer.restart();
  }

  function cancelPendingLaunch() {
    launchTimer.stop();
    pendingApp = null;
  }

  function launchApp(app) {
    if (!app || isLaunching)
      return;
    isLaunching = true;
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
