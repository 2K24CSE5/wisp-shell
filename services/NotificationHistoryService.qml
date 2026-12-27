pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import qs.configs

Singleton {
  id: root

  property var items: []
  property string searchQuery: ""
  readonly property bool isEmpty: items.length === 0
  readonly property int count: items.length

  readonly property var filteredItems: {
    const q = (root.searchQuery || "").trim().toLowerCase();
    if (q.length === 0)
      return root.items;
    return root.items.filter(item => {
      if (!item)
        return false;
      return (item.appName || "").toLowerCase().includes(q) || (item.summary || "").toLowerCase().includes(q) || (item.body || "").toLowerCase().includes(q);
    });
  }

  signal historyLoaded(var loadedItems)

  function maxLimit(): int {
    return Math.max(10, Math.min(100, Config.notificationHistoryLimit || 50));
  }

  function save(): void {
    if (!Directory.hasValidFileViewPath(historyFile))
      return;
    try {
      historyFile.setText(JSON.stringify(root.items));
    } catch (e) {}
  }

  function load(): void {
    if (!Directory.hasValidFileViewPath(historyFile))
      return;
    const raw = historyFile.text().trim();
    if (!raw)
      return;
    try {
      const parsed = JSON.parse(raw);
      if (!Array.isArray(parsed))
        return;
      root.items = parsed.slice(0, maxLimit());
      root.historyLoaded(root.items);
    } catch (e) {}
  }

  function record(entry): void {
    if (!entry || !Config.saveNotificationHistory)
      return;
    if ((!entry.summary || entry.summary.length === 0) && (!entry.body || entry.body.length === 0))
      return;
    root.items = [entry, ...root.items.filter(h => !(h.id === entry.id && h.summary === entry.summary && h.body === entry.body))].slice(0, maxLimit());
    root.save();
  }

  function remove(index: int): void {
    if (index < 0 || index >= root.items.length)
      return;
    const next = [...root.items];
    next.splice(index, 1);
    root.items = next;
    root.save();
  }

  function clear(): void {
    root.items = [];
    root.searchQuery = "";
    root.save();
  }

  function clearSearch(): void {
    root.searchQuery = "";
  }

  FileView {
    id: historyFile
    path: Directory.ready ? Directory.toFileUrl(Directory.notificationHistoryFile) : ""
    onLoaded: root.load()
  }
}
