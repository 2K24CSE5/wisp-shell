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
  property point lastPointerPosition: Qt.point(-1, -1)

  readonly property int resultCount: filteredApps.length
  readonly property bool hasQuery: searchQuery.length > 0
  readonly property bool hasResults: filteredApps.length > 0

  signal scrollToSelected(int index)
  signal focusRequested

  Connections {
    target: DesktopEntries.applications

    function onValuesChanged() {
      root.refreshApps();
      if (!root.isLaunching) {
        root.filterApps();
      }
    }
  }

  Component.onCompleted: {
    refreshApps();
    filterApps();
  }

  function open() {
    isLaunching = false;
    refreshApps();
    searchQuery = "";
    selectedIndex = 0;
    lastPointerPosition = Qt.point(-1, -1);
    filterApps();
    isOpen = true;
    scrollToSelected(0);
    focusRequested();
  }

  function close() {
    isOpen = false;
    isLaunching = false;
  }

  function toggle() {
    if (isOpen)
      close();
    else
      open();
  }

  function updateSearch(query) {
    if (!isLaunching && searchQuery !== query) {
      searchQuery = query;
    }
  }

  function clearSearchAndFocus() {
    if (isLaunching)
      return;
    searchQuery = "";
    selectedIndex = 0;
    scrollToSelected(0);
    focusRequested();
  }

  function refreshApps() {
    const entries = (typeof DesktopEntries !== "undefined" && DesktopEntries.applications && DesktopEntries.applications.values) ? DesktopEntries.applications.values : [];
    const list = [];
    for (let i = 0; i < entries.length; i++) {
      const app = entries[i];
      if (!app || app.noDisplay)
        continue;
      list.push(app);
    }
    list.sort((a, b) => (a.name || "").localeCompare(b.name || ""));
    allApps = list;
  }

  onSearchQueryChanged: {
    if (!isOpen || isLaunching)
      return;
    selectedIndex = 0;
    filterApps();
    scrollToSelected(0);
  }

  function filterApps() {
    const q = searchQuery.trim().toLowerCase();
    if (!q) {
      filteredApps = allApps;
      selectedIndex = allApps.length > 0 ? 0 : -1;
      return;
    }

    const results = [];
    for (let i = 0; i < allApps.length; i++) {
      const app = allApps[i];
      const name = (app.name || "").toLowerCase();
      const generic = (app.genericName || "").toLowerCase();
      const comment = (app.comment || "").toLowerCase();

      let score = 0;
      if (name.startsWith(q))
        score = 3;
      else if (name.includes(q))
        score = 2;
      else if (generic.includes(q) || comment.includes(q))
        score = 1;

      if (score > 0) {
        results.push({
          app: app,
          score: score
        });
      }
    }

    results.sort((a, b) => {
      if (b.score !== a.score)
        return b.score - a.score;
      return (a.app.name || "").localeCompare(b.app.name || "");
    });

    filteredApps = results.map(item => item.app);
    selectedIndex = filteredApps.length > 0 ? 0 : -1;
  }

  function appTitle(app) {
    if (!app || typeof app.name !== "string" || app.name.length === 0)
      return "Unknown";
    return app.name;
  }

  function appSubtitle(app) {
    if (!app)
      return "";
    if (typeof app.comment === "string" && app.comment.length > 0)
      return app.comment;
    if (typeof app.genericName === "string" && app.genericName.length > 0)
      return app.genericName;
    return "";
  }

  function appIconSource(app) {
    const rawIcon = (app && typeof app.icon === "string") ? app.icon.trim() : "";
    if (!rawIcon)
      return "";
    if (rawIcon.startsWith("file://") || rawIcon.startsWith("image://"))
      return rawIcon;
    if (rawIcon.startsWith("/"))
      return "file://" + rawIcon;
    return "image://icon/" + rawIcon;
  }

  function handleKeyEvent(event) {
    if (isLaunching)
      return;
    switch (event.key) {
    case Qt.Key_Down:
      moveSelectionDown();
      event.accepted = true;
      break;
    case Qt.Key_Up:
      moveSelectionUp();
      event.accepted = true;
      break;
    case Qt.Key_Return:
    case Qt.Key_Enter:
      launchSelected();
      event.accepted = true;
      break;
    case Qt.Key_Escape:
      close();
      event.accepted = true;
      break;
    }
  }

  function moveSelectionDown() {
    if (filteredApps.length === 0)
      return;
    selectedIndex = (selectedIndex + 1) % filteredApps.length;
    scrollToSelected(selectedIndex);
  }

  function moveSelectionUp() {
    if (filteredApps.length === 0)
      return;
    selectedIndex = (selectedIndex - 1 + filteredApps.length) % filteredApps.length;
    scrollToSelected(selectedIndex);
  }

  function handlePointerMove(index, windowX, windowY) {
    if (isLaunching)
      return;
    const pt = Qt.point(Math.round(windowX), Math.round(windowY));
    const moved = lastPointerPosition.x >= 0 && (Math.abs(pt.x - lastPointerPosition.x) > 1 || Math.abs(pt.y - lastPointerPosition.y) > 1);
    lastPointerPosition = pt;
    if (moved && index !== selectedIndex)
      selectedIndex = index;
  }

  function launchSelected() {
    if (isLaunching || filteredApps.length === 0 || selectedIndex < 0 || selectedIndex >= filteredApps.length) {
      return;
    }
    launchApp(filteredApps[selectedIndex]);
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
      if (!root.isOpen) {
        root.open();
      }
      root.updateSearch(query);
    }
  }
}
