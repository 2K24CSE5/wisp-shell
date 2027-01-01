pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.configs

Singleton {
  id: root

  property bool isOpen: false
  property bool searchOpen: false
  property string filterMode: "all"
  property rect anchorRect: Qt.rect(0, 0, 0, 0)
  property string searchQuery: ""
  property var items: []
  property bool historyLoaded: false
  property bool suppressNextCapture: false
  property string lastSeenText: ""
  property int nextIdCounter: 1

  readonly property string historyFileUrl: Directory.ready ? Directory.toFileUrl(Directory.clipboardHistoryFile) : ""
  readonly property bool hasPinnedItems: {
    const list = Array.isArray(root.items) ? root.items : [];
    for (let i = 0; i < list.length; i++) {
      if (list[i] && list[i].pinned)
        return true;
    }
    return false;
  }
  readonly property var filteredItems: {
    const q = String(root.searchQuery || "").trim().toLowerCase();
    const pinnedOnly = root.filterMode === "pinned";
    const list = Array.isArray(root.items) ? root.items : [];
    const out = [];
    for (let i = 0; i < list.length; i++) {
      const entry = list[i];
      if (!entry)
        continue;
      if (pinnedOnly && !entry.pinned)
        continue;
      if (q.length > 0 && String(entry.text || "").toLowerCase().indexOf(q) === -1)
        continue;
      out.push(entry);
    }
    return out;
  }

  function open(): void {
    anchorRect = Qt.rect(0, 0, 0, 0);
    isOpen = true;
  }

  function openFromWidget(rect: rect): void {
    anchorRect = rect;
    isOpen = true;
  }

  function close(): void {
    isOpen = false;
    searchOpen = false;
    searchQuery = "";
    anchorRect = Qt.rect(0, 0, 0, 0);
  }

  function toggle(): void {
    if (isOpen)
      close();
    else
      open();
  }

  function toggleFromWidget(rect: rect): void {
    if (isOpen)
      close();
    else
      openFromWidget(rect);
  }

  function previewText(raw: string): string {
    return String(raw || "").replace(/\s+/g, " ").trim();
  }

  function formatEntryMeta(entry: var): string {
    if (!entry)
      return "";
    const len = Number(entry.length) || String(entry.text || "").length;
    return len === 1 ? "1 char" : (len + " chars");
  }

  function sortAndTrim(list: var): var {
    const pinned = [];
    const regular = [];
    const limit = Math.max(10, Number(Config.clipboardHistoryLimit) || 50);
    for (let i = 0; i < list.length; i++) {
      const entry = list[i];
      if (!entry || entry.kind === "image" || typeof entry.text !== "string" || entry.text.length === 0)
        continue;
      if (entry.pinned)
        pinned.push(entry);
      else
        regular.push(entry);
    }
    return pinned.concat(regular.slice(0, limit));
  }

  function saveHistory(): void {
    if (!Directory.hasValidFileViewPath(historyFile))
      return;
    historyFile.setText(JSON.stringify(root.items, null, 2) + "\n");
  }

  function loadHistory(): void {
    if (!Directory.hasValidFileViewPath(historyFile))
      return;
    const raw = historyFile.text().trim();
    if (!raw) {
      root.items = [];
      root.historyLoaded = true;
      return;
    }
    try {
      const parsed = JSON.parse(raw);
      if (Array.isArray(parsed))
        root.items = sortAndTrim(parsed);
      else
        root.items = [];
    } catch (e) {
      root.items = [];
    }
    root.historyLoaded = true;
  }

  function recordText(raw: string): void {
    if (!Config.clipboardHistoryEnabled)
      return;
    const text = String(raw || "");
    if (text.trim().length === 0)
      return;
    if (suppressNextCapture) {
      suppressNextCapture = false;
      return;
    }
    root.lastSeenText = text;
    const existing = Array.isArray(root.items) ? root.items : [];
    let wasPinned = false;
    const rest = [];
    for (let i = 0; i < existing.length; i++) {
      const entry = existing[i];
      if (!entry)
        continue;
      if (entry.text === text) {
        wasPinned = Boolean(entry.pinned);
        continue;
      }
      rest.push(entry);
    }
    const entryId = "clip_" + Date.now() + "_" + (nextIdCounter++);
    const nextEntry = {
      id: entryId,
      text: text,
      preview: previewText(text).slice(0, 220),
      length: text.length,
      timestamp: Date.now(),
      pinned: wasPinned
    };
    root.items = sortAndTrim([nextEntry].concat(rest));
    saveHistory();
  }

  function copyById(entryId: string, closeAfter: bool): void {
    const list = Array.isArray(root.items) ? root.items : [];
    let found = null;
    for (let i = 0; i < list.length; i++) {
      if (list[i] && list[i].id === entryId) {
        found = list[i];
        break;
      }
    }
    if (!found)
      return;
    root.suppressNextCapture = true;
    root.lastSeenText = String(found.text || "");
    copyProc.command = ["wl-copy", "--", root.lastSeenText];
    copyProc.running = true;

    const rest = [];
    for (let i = 0; i < list.length; i++) {
      if (list[i] && list[i].id !== entryId)
        rest.push(list[i]);
    }
    const bumped = Object.assign({}, found, { timestamp: Date.now() });
    root.items = sortAndTrim([bumped].concat(rest));
    saveHistory();

    if (closeAfter)
      close();
  }

  function togglePin(entryId: string): void {
    const list = Array.isArray(root.items) ? root.items : [];
    const next = [];
    let anyPinned = false;
    for (let i = 0; i < list.length; i++) {
      const entry = list[i];
      if (!entry)
        continue;
      if (entry.id === entryId) {
        const flipped = !entry.pinned;
        if (flipped)
          anyPinned = true;
        next.push(Object.assign({}, entry, { pinned: flipped }));
      } else {
        if (entry.pinned)
          anyPinned = true;
        next.push(entry);
      }
    }
    root.items = sortAndTrim(next);
    if (!anyPinned)
      root.filterMode = "all";
    saveHistory();
  }

  function remove(entryId: string): void {
    const list = Array.isArray(root.items) ? root.items : [];
    const next = [];
    let removedText = "";
    for (let i = 0; i < list.length; i++) {
      if (list[i] && list[i].id === entryId) {
        removedText = String(list[i].text || "");
        continue;
      }
      if (list[i])
        next.push(list[i]);
    }
    root.items = next;
    if (removedText.length > 0 && (removedText === root.lastSeenText || (list.length > 0 && list[0] && list[0].id === entryId))) {
      root.suppressNextCapture = true;
      root.lastSeenText = "";
      copyProc.command = ["wl-copy", "--clear"];
      copyProc.running = true;
    }
    if (!hasPinnedItems)
      root.filterMode = "all";
    if (next.length === 0) {
      root.searchOpen = false;
      root.searchQuery = "";
    }
    saveHistory();
  }

  function clear(): void {
    const list = Array.isArray(root.items) ? root.items : [];
    const keep = [];
    let clearedCurrent = false;
    for (let i = 0; i < list.length; i++) {
      const entry = list[i];
      if (!entry)
        continue;
      if (entry.pinned)
        keep.push(entry);
      else if (String(entry.text || "") === root.lastSeenText)
        clearedCurrent = true;
    }
    root.items = keep;
    if (clearedCurrent || keep.length === 0) {
      root.suppressNextCapture = true;
      root.lastSeenText = "";
      copyProc.command = ["wl-copy", "--clear"];
      copyProc.running = true;
    }
    if (keep.length === 0) {
      root.filterMode = "all";
      root.searchOpen = false;
      root.searchQuery = "";
    }
    saveHistory();
  }

  function handleMimeTypes(rawTypes: string): void {
    if (!Config.clipboardHistoryEnabled)
      return;
    const types = String(rawTypes || "").trim();
    if (!types)
      return;
    // Skip sensitive / password-manager clipboard contents
    if (types.indexOf("x-kde-passwordManagerHint") !== -1) {
      suppressNextCapture = false;
      return;
    }
    if (!readProc.running)
      readProc.running = true;
  }

  function triggerReadClipboard(): void {
    if (!Config.clipboardHistoryEnabled)
      return;
    readDebounceTimer.restart();
  }

  Component.onCompleted: {
    if (Directory.hasValidFileViewPath(historyFile))
      historyFile.reload();
    watchProc.running = true;
  }

  Timer {
    id: readDebounceTimer
    interval: 80
    repeat: false
    onTriggered: {
      if (!typesProc.running)
        typesProc.running = true;
    }
  }

  Process {
    id: watchProc
    command: ["wl-paste", "--type", "text", "--watch", "printf", "%s\n", "__WISP_CLIP__"]
    stdout: SplitParser {
      onRead: data => {
        if (String(data || "").trim() === "__WISP_CLIP__")
          root.triggerReadClipboard();
      }
    }
  }

  Process {
    id: typesProc
    command: ["wl-paste", "--list-types"]
    stdout: StdioCollector {
      onStreamFinished: root.handleMimeTypes(text)
    }
  }

  Process {
    id: readProc
    command: ["wl-paste", "--no-newline", "--type", "text"]
    stdout: StdioCollector {
      onStreamFinished: root.recordText(text)
    }
  }

  Process {
    id: copyProc
    running: false
  }

  FileView {
    id: historyFile
    printErrors: false
    path: root.historyFileUrl
    onLoaded: root.loadHistory()
    onLoadFailed: {
      if (!root.historyLoaded)
        root.historyLoaded = true;
    }
  }

  Connections {
    target: Directory
    function onReadyChanged() {
      if (Directory.hasValidFileViewPath(historyFile))
        historyFile.reload();
    }
  }

  IpcHandler {
    target: "clipboard"

    function open(): void {
      root.open();
    }

    function close(): void {
      root.close();
    }

    function toggle(): void {
      root.toggle();
    }

    function clear(): void {
      root.clear();
    }
  }
}
