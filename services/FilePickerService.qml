pragma Singleton
import Quickshell
import QtQuick
import qs.configs
import qs.services

Singleton {
  id: root

  property bool isOpen: false
  property string title: "Select File"
  property string initialFolder: Quickshell.env("HOME") || "/"
  property url currentFolder: Directory.toFileUrl(initialFolder)
  property var nameFilters: ["*"]
  property bool showHidden: false
  property bool gridMode: Boolean(Config.filePickerGridMode)
  property string searchQuery: ""
  property string selectedUrl: ""
  property var history: []
  property int historyIndex: -1
  property var onSelectCallback: null
  property var onCloseCallback: null

  readonly property string homeDir: Quickshell.env("HOME") || ""

  Connections {
    target: NiriService
    function onOverviewOpenChanged() {
      if (root.isOpen)
        root.close(true);
    }
  }

  readonly property var bookmarks: [
    { label: "Home", icon: "home", path: homeDir || "/" },
    { label: "Desktop", icon: "desktop_windows", path: (homeDir || "") + "/Desktop" },
    { label: "Downloads", icon: "download", path: (homeDir || "") + "/Downloads" },
    { label: "Pictures", icon: "photo_library", path: (homeDir || "") + "/Pictures" },
    { label: "Documents", icon: "description", path: (homeDir || "") + "/Documents" },
    { label: "Videos", icon: "movie", path: (homeDir || "") + "/Videos" },
    { label: "Music", icon: "music_note", path: (homeDir || "") + "/Music" },
    { label: "Root", icon: "hard_drive", path: "/" }
  ]

  readonly property string currentPath: cleanPath(currentFolder)
  readonly property bool isAtRoot: currentPath === "/"
  readonly property bool canGoBack: historyIndex > 0
  readonly property bool canGoForward: historyIndex < history.length - 1

  readonly property var breadcrumbs: {
    const clean = root.currentPath;
    if (clean === "/")
      return [{ label: "/", path: "/" }];
    const parts = clean.split("/").filter(p => p.length > 0);
    const out = [{ label: "/", path: "/" }];
    let accum = "";
    for (let i = 0; i < parts.length; i++) {
      accum += "/" + parts[i];
      out.push({ label: parts[i], path: accum });
    }
    return out;
  }

  readonly property var activeNameFilters: {
    const q = searchQuery.trim();
    const base = (Array.isArray(nameFilters) && nameFilters.length > 0) ? nameFilters : ["*"];
    if (q.length === 0)
      return base;
    if (base.length === 1 && base[0] === "*")
      return ["*" + q + "*"];
    const out = [];
    for (let i = 0; i < base.length; i++) {
      const f = base[i].trim();
      if (f.startsWith("*."))
        out.push("*" + q + "*" + f.slice(1));
      else
        out.push("*" + q + "*");
    }
    return out;
  }

  function cleanPath(folderUrl): string {
    const raw = (folderUrl ? folderUrl.toString() : "").replace(/^file:\/\//, "").replace(/\/+$/, "");
    return raw.length > 0 ? raw : "/";
  }

  function isImageName(name: string): bool {
    const lower = (name || "").toLowerCase();
    return lower.endsWith(".png") || lower.endsWith(".jpg") || lower.endsWith(".jpeg") || lower.endsWith(".webp") || lower.endsWith(".gif") || lower.endsWith(".avif");
  }

  function setFolder(pathStr: string, pushHistory: bool): void {
    const targetUrl = Directory.toFileUrl(pathStr);
    const resolved = cleanPath(targetUrl);
    if (pushHistory) {
      let nextHist = historyIndex < history.length - 1 ? history.slice(0, historyIndex + 1) : history.slice();
      if (nextHist.length === 0 || nextHist[nextHist.length - 1] !== resolved) {
        nextHist.push(resolved);
        history = nextHist;
        historyIndex = nextHist.length - 1;
      }
    }
    currentFolder = targetUrl;
    searchQuery = "";
    selectedUrl = "";
  }

  function open(options): void {
    const opts = options || ({});
    title = opts.title || "Select File";
    initialFolder = opts.initialFolder || homeDir || "/";
    nameFilters = Array.isArray(opts.nameFilters) && opts.nameFilters.length > 0 ? opts.nameFilters : ["*"];
    gridMode = Boolean(Config.filePickerGridMode);
    showHidden = opts.showHidden !== undefined ? Boolean(opts.showHidden) : false;
    searchQuery = "";
    history = [];
    historyIndex = -1;
    onSelectCallback = typeof opts.onSelect === "function" ? opts.onSelect : null;
    onCloseCallback = typeof opts.onClose === "function" ? opts.onClose : null;
    setFolder(initialFolder, true);
    isOpen = true;
  }

  function close(skipReturn): void {
    const returnCb = skipReturn ? null : onCloseCallback;
    isOpen = false;
    selectedUrl = "";
    onSelectCallback = null;
    onCloseCallback = null;
    if (returnCb)
      returnCb();
  }

  function navigateTo(folderUrl): void {
    if (folderUrl && folderUrl.toString().length > 0)
      setFolder(cleanPath(folderUrl), true);
  }

  function navigatePath(pathStr: string): void {
    if (pathStr && pathStr.length > 0)
      setFolder(pathStr, true);
  }

  function goBack(): void {
    if (!canGoBack)
      return;
    historyIndex -= 1;
    setFolder(history[historyIndex], false);
  }

  function goForward(): void {
    if (!canGoForward)
      return;
    historyIndex += 1;
    setFolder(history[historyIndex], false);
  }

  function goUp(): void {
    if (isAtRoot)
      return;
    const idx = currentPath.lastIndexOf("/");
    const parent = idx <= 0 ? "/" : currentPath.slice(0, idx);
    setFolder(parent, true);
  }

  function toggleHidden(): void {
    showHidden = !showHidden;
  }

  function toggleGridMode(): void {
    const next = !gridMode;
    gridMode = next;
    Config.saveSettings({
      filePickerGridMode: next
    });
  }

  function selectFile(path: string): void {
    const cb = onSelectCallback;
    close();
    if (cb)
      cb(path);
  }
}
