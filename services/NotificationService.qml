pragma Singleton
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import QtQuick
import qs.configs
import qs.services

Singleton {
  id: root

  property bool centerOpen: false
  property bool readyForPopups: false
  property rect anchorRect: Qt.rect(0, 0, 0, 0)

  Connections {
    target: NiriService
    function onOverviewOpenChanged() {
      if (!NiriService.overviewOpen && root.centerOpen)
        root.closeCenter();
    }
  }
  readonly property bool doNotDisturb: Boolean(Config.doNotDisturb)
  readonly property bool activeWindowFullscreen: {
    const win = NiriService.activeWindow;
    if (!win)
      return false;
    if (win.is_fullscreen === true)
      return true;
    const size = win.layout && win.layout.window_size;
    if (!size || size.length < 2 || Quickshell.screens.length === 0)
      return false;
    const screen = Quickshell.screens[0];
    return screen.width > 0 && screen.height > 0 && size[0] >= screen.width && size[1] >= screen.height;
  }
  readonly property bool effectiveDnd: doNotDisturb || (Boolean(Config.dndOnFullscreen) && activeWindowFullscreen)
  property var activePopups: []
  property var activePopupIds: []
  property var collapsedApps: ({})
  property var notificationTimes: []
  property var historyItems: []
  property string historySearchQuery: ""
  property int timeRevision: 0
  readonly property bool isHistoryEmpty: historyItems.length === 0
  readonly property var filteredHistoryItems: {
    const q = (root.historySearchQuery || "").trim().toLowerCase();
    if (q.length === 0)
      return root.historyItems;
    return root.historyItems.filter(item => {
      if (!item)
        return false;
      return (item.appName || "").toLowerCase().includes(q) || (item.summary || "").toLowerCase().includes(q) || (item.body || "").toLowerCase().includes(q);
    });
  }

  property var dismissedIds: ({})
  property var popupExpiries: []
  property var notificationGroups: []
  property int trackedCount: 0

  property bool clearingAll: false
  property var centerDismissingIds: ({})
  property var seenNotifIds: ({})
  property var toastDismissingGroupApps: ({})
  property var toastDismissingRowIds: ({})
  property var expandedNotifIds: ({})

  readonly property alias notifications: server.trackedNotifications
  readonly property int unreadCount: trackedCount
  readonly property bool isEmpty: trackedCount === 0
  readonly property bool hasPopups: !centerOpen && !effectiveDnd && activePopupIds.length > 0
  readonly property int activeDismissingCount: Object.keys(centerDismissingIds).length

  function clearDismissed(notifId): void {
    if (!root.dismissedIds[notifId])
      return;
    const cleaned = Object.assign({}, root.dismissedIds);
    delete cleaned[notifId];
    root.dismissedIds = cleaned;
  }

  function resolveAppName(notif): string {
    if (!notif)
      return "System";
    try {
      if (notif.appName && notif.appName.trim().length > 0)
        return notif.appName.trim();
      const entry = notif.desktopEntry ? notif.desktopEntry.trim() : "";
      if (entry.length > 0) {
        const de = DesktopEntries.byId(entry);
        if (de && de.name && de.name.trim().length > 0)
          return de.name.trim();
        const parts = entry.split(".");
        const tail = parts[parts.length - 1];
        if (tail && tail.length > 0)
          return tail.charAt(0).toUpperCase() + tail.slice(1);
      }
      return "System";
    } catch (e) {
      return "System";
    }
  }

  function isNiri(appName): bool {
    return (appName || "").toLowerCase() === "niri";
  }

  function iconSourceFor(appIcon): string {
    if (!appIcon || typeof appIcon !== "string")
      return "";
    const trimmed = appIcon.trim();
    if (trimmed.length === 0)
      return "";
    if (trimmed.startsWith("file://") || trimmed.startsWith("image://"))
      return trimmed;
    if (trimmed.startsWith("/"))
      return "file://" + trimmed;
    return "image://icon/" + trimmed;
  }

  function avatarImageSource(notif): string {
    if (!notif)
      return "";
    try {
      const img = notif.image;
      if (!img || typeof img !== "string")
        return "";
      const trimmed = img.trim();
      if (trimmed.length === 0)
        return "";
      if (trimmed.startsWith("file://") || trimmed.startsWith("image://"))
        return trimmed;
      if (trimmed.startsWith("/"))
        return "file://" + trimmed;
      return "";
    } catch (e) {
      return "";
    }
  }

  function fallbackIconForApp(appName, isCriticalRow = false): string {
    if (isCriticalRow)
      return "priority_high";
    if (isNiri(appName))
      return "local_fire_department";
    return "notifications";
  }

  function inlineMessage(notif): string {
    if (!notif)
      return "";
    const summaryText = notif.summary ? notif.summary : "";
    const bodyText = notif.body ? notif.body : "";
    if (summaryText.length > 0 && bodyText.length > 0)
      return summaryText + " " + bodyText;
    return summaryText.length > 0 ? summaryText : bodyText;
  }

  function isNotifExpanded(notifId): bool {
    return notifId >= 0 && Boolean(root.expandedNotifIds[notifId]);
  }

  function toggleNotifExpanded(notifId): void {
    if (notifId < 0)
      return;
    const next = Object.assign({}, root.expandedNotifIds);
    if (next[notifId])
      delete next[notifId];
    else
      next[notifId] = true;
    root.expandedNotifIds = next;
  }

  function hasExpandableMessage(notif, isTruncated = false): bool {
    const msg = inlineMessage(notif);
    if (msg.length === 0)
      return false;
    const bodyText = notif && notif.body ? notif.body : "";
    const notifId = notif ? notif.id : -1;
    return isTruncated || isNotifExpanded(notifId) || bodyText.length > 64 || msg.length > 72;
  }

  function defaultAction(notif): var {
    if (!notif || !notif.actions)
      return null;
    for (let i = 0; i < notif.actions.length; i++) {
      const act = notif.actions[i];
      if (act && act.identifier === "default")
        return act;
    }
    return null;
  }

  function setToastHovered(notifId: int, hovered: bool): void {
    if (notifId < 0 || (hovered && !Config.toastPauseOnHover))
      return;
    const now = Date.now();
    let changed = false;
    const updated = root.popupExpiries.map(item => {
      if (item.id !== notifId || (item.critical && !Config.criticalAutoDismiss))
        return item;
      if (hovered && !item.paused) {
        changed = true;
        return {
          id: item.id,
          critical: item.critical,
          durationMs: item.durationMs,
          expiresAt: item.expiresAt,
          paused: true,
          remainingMs: Math.max(250, item.expiresAt - now)
        };
      }
      if (!hovered && item.paused) {
        changed = true;
        return {
          id: item.id,
          critical: item.critical,
          durationMs: item.durationMs,
          expiresAt: now + Math.max(250, item.remainingMs),
          paused: false,
          remainingMs: item.remainingMs
        };
      }
      return item;
    });
    if (changed)
      root.popupExpiries = updated;
  }

  function setToastGroupHovered(items, hovered: bool): void {
    if (!items)
      return;
    for (let i = 0; i < items.length; i++) {
      const n = items[i];
      if (n && typeof n.id === "number")
        setToastHovered(n.id, hovered);
    }
  }

  function requestToastGroupClose(appName: string, items, durationMs: int): void {
    if (!items || items.length === 0 || root.isToastGroupDismissing(appName, items))
      return;
    const nextGroup = Object.assign({}, root.toastDismissingGroupApps);
    nextGroup[appName] = true;
    root.toastDismissingGroupApps = nextGroup;
    toastGroupDismissTimer.targetAppName = appName;
    toastGroupDismissTimer.targetItems = [...items];
    toastGroupDismissTimer.interval = durationMs;
    toastGroupDismissTimer.restart();
  }

  function visibleActions(notif): var {
    if (!notif || !notif.actions)
      return [];
    const out = [];
    for (let i = 0; i < notif.actions.length; i++) {
      const act = notif.actions[i];
      if (act && typeof act.text === "string" && act.text.trim().length > 0)
        out.push(act);
    }
    return out;
  }

  function markSeen(notifId): void {
    if (notifId < 0 || root.seenNotifIds[notifId])
      return;
    const next = Object.assign({}, root.seenNotifIds);
    next[notifId] = true;
    root.seenNotifIds = next;
  }

  function isSeen(notifId): bool {
    return notifId >= 0 && Boolean(root.seenNotifIds[notifId]);
  }

  function clearSeen(notifId): void {
    if (notifId < 0 || !root.seenNotifIds[notifId])
      return;
    const next = Object.assign({}, root.seenNotifIds);
    delete next[notifId];
    root.seenNotifIds = next;
  }

  function clearSeenForGroup(groupItems): void {
    if (!groupItems || groupItems.length === 0)
      return;
    const next = Object.assign({}, root.seenNotifIds);
    for (let i = 0; i < groupItems.length; i++) {
      if (groupItems[i])
        delete next[groupItems[i].id];
    }
    root.seenNotifIds = next;
  }

  function isCenterRowDismissing(notifId): bool {
    return notifId >= 0 && Boolean(root.centerDismissingIds[notifId]);
  }

  function isCenterGroupDismissing(items): bool {
    if (!items || items.length === 0)
      return false;
    return centerRemainingCount(items) === 0;
  }

  function centerRemainingCount(items): int {
    if (!items)
      return 0;
    let count = 0;
    for (let i = 0; i < items.length; i++) {
      if (items[i] && !root.centerDismissingIds[items[i].id])
        count++;
    }
    return count;
  }

  function isToastGroupDismissing(appName, items): bool {
    if (root.toastDismissingGroupApps[appName])
      return true;
    if (!items || items.length === 0)
      return false;
    let dismissingCount = 0;
    for (let i = 0; i < items.length; i++) {
      if (items[i] && root.toastDismissingRowIds[items[i].id])
        dismissingCount++;
    }
    return Math.max(0, items.length - dismissingCount) === 0;
  }

  function isToastRowDismissing(notifId): bool {
    return notifId >= 0 && Boolean(root.toastDismissingRowIds[notifId]);
  }

  function groupNotifications(list, filterIds): var {
    const byApp = new Map();
    const appOrder = [];
    const seenIds = new Set();

    for (let i = 0; i < list.length; i++) {
      const notif = list[i];
      let notifId = -1;
      let appName = "System";
      let appIcon = "";
      try {
        if (!notif)
          continue;
        notifId = notif.id;
        appName = root.resolveAppName(notif);
        appIcon = notif.appIcon || "";
      } catch (e) {
        continue;
      }

      if (seenIds.has(notifId) || root.dismissedIds[notifId])
        continue;
      if (filterIds && filterIds.indexOf(notifId) === -1)
        continue;
      seenIds.add(notifId);

      if (!byApp.has(appName)) {
        byApp.set(appName, {
          appName: appName,
          appIcon: appIcon,
          notifications: []
        });
        appOrder.push(appName);
      }
      const grp = byApp.get(appName);
      if (!grp.appIcon && appIcon)
        grp.appIcon = appIcon;
      grp.notifications.push(notif);
    }

    const groups = [];
    for (let i = 0; i < appOrder.length; i++)
      groups.push(byApp.get(appOrder[i]));
    return {
      groups: groups,
      count: seenIds.size
    };
  }

  readonly property var toastGroups: {
    if (!root.hasPopups)
      return [];
    const maxToasts = Math.max(1, Number(Config.maxVisibleToasts) || 3);
    return root.groupNotifications(root.activePopups, root.activePopupIds.slice(0, maxToasts)).groups;
  }

  function rebuildNotificationGroups(pendingNotif = null): void {
    const list = [...server.trackedNotifications.values];
    if (pendingNotif && pendingNotif.tracked)
      list.unshift(pendingNotif);
    const result = root.groupNotifications(list, null);
    root.trackedCount = result.count;
    root.notificationGroups = result.groups;
    if (result.count === 0) {
      root.centerDismissingIds = ({});
      root.clearingAll = false;
    }
  }

  function syncToastExpiry(): void {
    const incoming = root.hasPopups ? root.activePopups : [];
    const now = Date.now();
    const updated = [];

    for (let i = 0; i < incoming.length; i++) {
      const n = incoming[i];
      let notifId = -1;
      try {
        if (!n)
          continue;
        notifId = n.id;
      } catch (e) {
        continue;
      }

      if (root.dismissedIds[notifId] || root.activePopupIds.indexOf(notifId) === -1)
        continue;

      const existing = root.popupExpiries.find(item => item.id === notifId);
      if (existing) {
        updated.push({
          id: notifId,
          critical: existing.critical,
          durationMs: existing.durationMs,
          expiresAt: existing.expiresAt,
          paused: Boolean(existing.paused),
          remainingMs: existing.remainingMs || 0
        });
      } else {
        const timeoutMs = popupTimeoutMs(n);
        updated.push({
          id: notifId,
          critical: root.isCritical(n),
          durationMs: timeoutMs,
          expiresAt: now + timeoutMs,
          paused: false,
          remainingMs: timeoutMs
        });
      }
    }

    root.popupExpiries = updated;
  }

  onCenterOpenChanged: syncToastExpiry()
  onActivePopupIdsChanged: syncToastExpiry()
  onActivePopupsChanged: syncToastExpiry()

  function isCritical(notif): bool {
    try {
      return Boolean(notif && notif.urgency === 2);
    } catch (e) {
      return false;
    }
  }

  function popupTimeoutMs(notif): int {
    const defaultMs = Math.max(1500, Math.min(30000, Math.round((Number(Config.toastTimeout) || 5) * 1000)));
    try {
      if (!notif || notif.expireTimeout <= 0)
        return defaultMs;
      const ms = notif.expireTimeout > 120 ? notif.expireTimeout : notif.expireTimeout * 1000;
      return Math.max(1500, Math.min(30000, Math.round(ms)));
    } catch (e) {
      return defaultMs;
    }
  }

  function toggleDoNotDisturb(): void {
    Config.saveSettings({
      doNotDisturb: !Config.doNotDisturb
    });
  }

  function toggleApp(appName: string): void {
    const updated = Object.assign({}, root.collapsedApps);
    updated[appName] = !updated[appName];
    root.collapsedApps = updated;
  }

  function isAppCollapsed(appName: string): bool {
    return Boolean(root.collapsedApps[appName]);
  }

  function relativeTime(notif): string {
    root.timeRevision;
    let notifId = -1;
    try {
      notifId = notif ? notif.id : -1;
    } catch (e) {
      return "now";
    }
    const entry = notifId >= 0 ? root.notificationTimes.find(item => item.id === notifId) : null;
    const minutes = entry ? Math.floor((Date.now() - entry.receivedAt) / 60000) : 0;
    if (minutes < 1)
      return "now";
    if (minutes < 60)
      return minutes + "m";
    const hours = Math.floor(minutes / 60);
    if (hours < 24)
      return hours + "h";
    return Math.floor(hours / 24) + "d";
  }

  function openCenter(): void {
    root.anchorRect = Qt.rect(0, 0, 0, 0);
    root.timeRevision++;
    root.centerOpen = true;
    root.activePopupIds = [];
    root.activePopups = [];
  }

  function closeCenter(): void {
    root.centerOpen = false;
    root.historySearchQuery = "";
  }

  function clearHistorySearch(): void {
    root.historySearchQuery = "";
  }

  function toggleCenter(): void {
    if (root.centerOpen)
      root.closeCenter();
    else
      root.openCenter();
  }

  function toggleCenterFromWidget(rect): void {
    if (root.centerOpen) {
      root.closeCenter();
    } else {
      root.anchorRect = rect;
      root.centerOpen = true;
      root.activePopupIds = [];
      root.activePopups = [];
    }
  }

  function requestCenterDismiss(notif, durationMs: int): void {
    if (!notif || root.clearingAll || root.centerDismissingIds[notif.id])
      return;

    if (root.unreadCount - root.activeDismissingCount <= 1) {
      requestClearAll(durationMs);
      return;
    }

    const next = Object.assign({}, root.centerDismissingIds);
    next[notif.id] = true;
    root.centerDismissingIds = next;

    centerRowDismissTimer.pendingNotif = notif;
    centerRowDismissTimer.interval = durationMs;
    centerRowDismissTimer.restart();
  }

  function requestCenterGroupDismiss(items, durationMs: int): void {
    if (!items || items.length === 0 || root.clearingAll)
      return;

    const toDismiss = [];
    for (let i = 0; i < items.length; i++) {
      const n = items[i];
      if (n && !root.centerDismissingIds[n.id])
        toDismiss.push(n);
    }
    if (toDismiss.length === 0)
      return;

    if (root.unreadCount - root.activeDismissingCount <= toDismiss.length) {
      requestClearAll(durationMs);
      return;
    }

    const next = Object.assign({}, root.centerDismissingIds);
    for (let i = 0; i < toDismiss.length; i++)
      next[toDismiss[i].id] = true;
    root.centerDismissingIds = next;

    centerGroupDismissTimer.pendingNotifs = toDismiss;
    centerGroupDismissTimer.interval = durationMs;
    centerGroupDismissTimer.restart();
  }

  function requestClearAll(durationMs: int): void {
    if (root.clearingAll)
      return;
    root.clearingAll = true;
    clearAllTimer.interval = durationMs;
    clearAllTimer.restart();
  }

  function requestToastClose(appName: string, items, notif, durationMs: int): void {
    if (items && items.length <= 1) {
      if (!root.toastDismissingGroupApps[appName] && appName.length > 0) {
        const next = Object.assign({}, root.toastDismissingGroupApps);
        next[appName] = true;
        root.toastDismissingGroupApps = next;

        toastGroupDismissTimer.targetAppName = appName;
        toastGroupDismissTimer.targetItems = items;
        toastGroupDismissTimer.interval = durationMs;
        toastGroupDismissTimer.restart();
      }
      return;
    }

    if (!notif || root.toastDismissingGroupApps[appName] || root.toastDismissingRowIds[notif.id])
      return;

    const next = Object.assign({}, root.toastDismissingRowIds);
    next[notif.id] = true;
    root.toastDismissingRowIds = next;

    toastRowDismissTimer.pendingNotif = notif;
    toastRowDismissTimer.interval = durationMs;
    toastRowDismissTimer.restart();
  }

  function dismissNotification(notif): void {
    if (!notif)
      return;
    let notifId = -1;
    try {
      notifId = notif.id;
    } catch (e) {
      return;
    }
    const nextDismissed = Object.assign({}, root.dismissedIds);
    nextDismissed[notifId] = true;
    root.dismissedIds = nextDismissed;

    const nextExpanded = Object.assign({}, root.expandedNotifIds);
    delete nextExpanded[notifId];
    root.expandedNotifIds = nextExpanded;

    root.dismissPopupById(notifId);
    root.notificationTimes = root.notificationTimes.filter(item => item.id !== notifId);
    root.rebuildNotificationGroups();
    try {
      notif.dismiss();
    } catch (e) {}
  }

  function dismissPopupById(notifId): void {
    root.activePopupIds = root.activePopupIds.filter(id => id !== notifId);
    root.activePopups = root.activePopups.filter(n => {
      try {
        return Boolean(n) && n.id !== notifId;
      } catch (e) {
        return false;
      }
    });
    const nextRow = Object.assign({}, root.toastDismissingRowIds);
    delete nextRow[notifId];
    root.toastDismissingRowIds = nextRow;
  }

  function dismissPopup(notif): void {
    if (!notif)
      return;
    try {
      root.dismissPopupById(notif.id);
    } catch (e) {}
  }

  function dismissPopupGroup(appName: string): void {
    const keepIds = [];
    const keepNotifs = [];
    for (let i = 0; i < root.activePopups.length; i++) {
      const n = root.activePopups[i];
      try {
        if (!n)
          continue;
        const name = root.resolveAppName(n);
        if (name !== appName) {
          keepIds.push(n.id);
          keepNotifs.push(n);
        }
      } catch (e) {}
    }
    root.activePopupIds = keepIds;
    root.activePopups = keepNotifs;

    const nextGroup = Object.assign({}, root.toastDismissingGroupApps);
    delete nextGroup[appName];
    root.toastDismissingGroupApps = nextGroup;
  }

  function invokeAction(notif, actionItem, dismissToastAfter: bool): void {
    if (actionItem && typeof actionItem.invoke === "function")
      actionItem.invoke();
    if (dismissToastAfter && notif)
      root.dismissPopup(notif);
  }

  function saveHistory(): void {
    if (!Directory.hasValidFileViewPath(historyFile))
      return;
    try {
      historyFile.setText(JSON.stringify(root.historyItems));
    } catch (e) {}
  }

  function loadHistory(): void {
    if (!Directory.hasValidFileViewPath(historyFile))
      return;
    const raw = historyFile.text().trim();
    if (!raw)
      return;
    try {
      const parsed = JSON.parse(raw);
      if (!Array.isArray(parsed))
        return;
      const limit = Math.max(10, Math.min(100, Config.notificationHistoryLimit || 50));
      root.historyItems = parsed.slice(0, limit);
      const merged = new Map();
      for (let i = 0; i < root.historyItems.length; i++) {
        const item = root.historyItems[i];
        if (item && typeof item.id === "number" && typeof item.receivedAt === "number")
          merged.set(item.id, item.receivedAt);
      }
      for (let i = 0; i < root.notificationTimes.length; i++) {
        const item = root.notificationTimes[i];
        if (item && typeof item.id === "number" && typeof item.receivedAt === "number" && !merged.has(item.id))
          merged.set(item.id, item.receivedAt);
      }
      const out = [];
      merged.forEach((receivedAt, id) => out.push({ id: id, receivedAt: receivedAt }));
      root.notificationTimes = out;
      root.timeRevision++;
    } catch (e) {}
  }

  function recordHistory(notif): void {
    if (!notif || !Config.saveNotificationHistory)
      return;
    try {
      const notifId = notif.id;
      const appName = root.resolveAppName(notif);
      const summary = notif.summary ? String(notif.summary) : "";
      const body = notif.body ? String(notif.body) : "";
      if (summary.length === 0 && body.length === 0)
        return;
      const entryTime = root.notificationTimes.find(t => t.id === notifId);
      const entry = {
        id: notifId,
        appName: appName,
        appIcon: notif.appIcon ? String(notif.appIcon) : "",
        summary: summary,
        body: body,
        receivedAt: entryTime ? entryTime.receivedAt : Date.now(),
        critical: root.isCritical(notif)
      };
      const limit = Math.max(10, Math.min(100, Config.notificationHistoryLimit || 50));
      root.historyItems = [entry, ...root.historyItems.filter(h => !(h.id === notifId && h.summary === summary && h.body === body))].slice(0, limit);
      root.saveHistory();
    } catch (e) {}
  }

  function removeHistoryItem(index: int): void {
    if (index < 0 || index >= root.historyItems.length)
      return;
    const next = [...root.historyItems];
    next.splice(index, 1);
    root.historyItems = next;
    root.saveHistory();
  }

  function clearHistory(): void {
    root.historyItems = [];
    root.historySearchQuery = "";
    root.saveHistory();
  }

  function relativeTimeFromMs(receivedAt): string {
    const rev = root.timeRevision;
    void rev;
    if (typeof receivedAt !== "number" || receivedAt <= 0)
      return "";
    const diffSec = Math.max(0, Math.floor((Date.now() - receivedAt) / 1000));
    if (diffSec < 60)
      return "now";
    const diffMin = Math.floor(diffSec / 60);
    if (diffMin < 60)
      return diffMin + "m";
    const diffHr = Math.floor(diffMin / 60);
    if (diffHr < 24)
      return diffHr + "h";
    const diffDay = Math.floor(diffHr / 24);
    return diffDay + "d";
  }

  function playNotificationSound(isCritical: bool): void {
    if (!Config.notificationSound || root.effectiveDnd || !root.readyForPopups)
      return;
    const file = isCritical ? "notification-critical.wav" : "notification.wav";
    Quickshell.execDetached(["pw-play", Directory.shellDir + "/assets/sounds/" + file]);
  }

  function dismissAll(): void {
    const list = [...server.trackedNotifications.values];
    const nextDismissed = Object.assign({}, root.dismissedIds);
    for (let i = 0; i < list.length; i++) {
      try {
        if (list[i])
          nextDismissed[list[i].id] = true;
      } catch (e) {}
    }
    root.dismissedIds = nextDismissed;
    root.activePopupIds = [];
    root.activePopups = [];
    root.notificationTimes = [];
    for (let i = 0; i < list.length; i++) {
      if (list[i])
        root.recordHistory(list[i]);
    }
    root.trackedCount = 0;
    root.notificationGroups = [];
    root.centerDismissingIds = ({});
    root.clearingAll = false;
    root.expandedNotifIds = ({});

    for (let i = 0; i < list.length; i++) {
      try {
        if (list[i])
          list[i].dismiss();
      } catch (e) {}
    }
  }

  Timer {
    id: clearAllTimer
    interval: 150
    onTriggered: root.dismissAll()
  }

  Timer {
    id: centerRowDismissTimer
    property var pendingNotif: null
    interval: 150
    onTriggered: {
      const target = pendingNotif;
      pendingNotif = null;
      if (target) {
        const next = Object.assign({}, root.centerDismissingIds);
        delete next[target.id];
        root.centerDismissingIds = next;
        root.dismissNotification(target);
      }
    }
  }

  Timer {
    id: centerGroupDismissTimer
    property var pendingNotifs: []
    interval: 150
    onTriggered: {
      const targets = pendingNotifs;
      pendingNotifs = [];
      if (!targets || targets.length === 0)
        return;
      const next = Object.assign({}, root.centerDismissingIds);
      for (let i = 0; i < targets.length; i++) {
        const target = targets[i];
        if (!target)
          continue;
        delete next[target.id];
        root.dismissNotification(target);
      }
      root.centerDismissingIds = next;
    }
  }

  Timer {
    id: toastGroupDismissTimer
    property string targetAppName: ""
    property var targetItems: []
    interval: 150
    onTriggered: {
      const app = targetAppName;
      const items = targetItems;
      targetAppName = "";
      targetItems = [];
      root.clearSeenForGroup(items);
      if (app.length > 0)
        root.dismissPopupGroup(app);
    }
  }

  Timer {
    id: toastRowDismissTimer
    property var pendingNotif: null
    interval: 150
    onTriggered: {
      const target = pendingNotif;
      pendingNotif = null;
      if (target) {
        root.clearSeen(target.id);
        root.dismissPopup(target);
      }
    }
  }

  Connections {
    target: server.trackedNotifications
    function onValuesChanged(): void {
      root.rebuildNotificationGroups();
    }
  }

  Timer {
    id: expirySweepTimer
    interval: 150
    repeat: true
    running: root.popupExpiries.length > 0
    onTriggered: {
      const now = Date.now();
      const expiredIds = [];
      for (let i = 0; i < root.popupExpiries.length; i++) {
        const item = root.popupExpiries[i];
        if ((!item.critical || Config.criticalAutoDismiss) && !item.paused && now >= item.expiresAt)
          expiredIds.push(item.id);
      }
      for (let i = 0; i < expiredIds.length; i++)
        root.dismissPopupById(expiredIds[i]);
    }
  }

  NotificationServer {
    id: server
    bodySupported: true
    bodyMarkupSupported: false
    actionsSupported: true
    imageSupported: true
    persistenceSupported: true
    keepOnReload: true

    onNotification: notif => {
      const notifId = notif.id;
      root.clearDismissed(notifId);

      notif.tracked = true;
      const existingTime = root.notificationTimes.find(item => item.id === notifId);
      if (!existingTime || root.readyForPopups) {
        root.notificationTimes = [...root.notificationTimes.filter(item => item.id !== notifId),
          {
            id: notifId,
            receivedAt: (!root.readyForPopups && existingTime) ? existingTime.receivedAt : Date.now()
          }
        ];
      }

      if (root.readyForPopups && !root.effectiveDnd && !root.centerOpen && (!notif.transient || root.isNiri(notif.appName))) {
        root.playNotificationSound(root.isCritical(notif));
        root.activePopupIds = [notifId, ...root.activePopupIds.filter(id => id !== notifId)];
        root.activePopups = [notif, ...root.activePopups.filter(n => {
            try {
              return Boolean(n) && n.id !== notifId;
            } catch (e) {
              return false;
            }
          })];
      }

      notif.closed.connect(() => {
        root.recordHistory(notif);
        root.clearDismissed(notifId);
        root.dismissPopupById(notifId);
        root.clearSeen(notifId);
        root.notificationTimes = root.notificationTimes.filter(item => item.id !== notifId);
        root.rebuildNotificationGroups();
      });

      root.rebuildNotificationGroups(notif);
    }
  }

  Component.onCompleted: rebuildNotificationGroups()

  FileView {
    id: historyFile
    path: Directory.ready ? Directory.toFileUrl(Directory.notificationHistoryFile) : ""
    onLoaded: root.loadHistory()
  }

  Timer {
    id: startupPopupGuard
    interval: 400
    running: true
    onTriggered: root.readyForPopups = true
  }

  Timer {
    interval: 60000
    repeat: true
    running: root.centerOpen || root.hasPopups
    onTriggered: root.timeRevision++
  }

  IpcHandler {
    target: "notification"

    function toggle(): void {
      root.toggleCenter();
    }

    function open(): void {
      root.openCenter();
    }

    function close(): void {
      root.closeCenter();
    }

    function toggleDnd(): void {
      root.toggleDoNotDisturb();
    }

    function clearAll(): void {
      root.dismissAll();
    }
  }
}
