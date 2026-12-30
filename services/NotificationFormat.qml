pragma Singleton
import Quickshell
import QtQuick

Singleton {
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
      const candidates = [notif.image, notif.appIcon];
      for (let i = 0; i < candidates.length; i++) {
        const raw = candidates[i];
        if (!raw || typeof raw !== "string")
          continue;
        const trimmed = raw.trim();
        if (trimmed.length === 0)
          continue;
        if (trimmed.startsWith("file://") || trimmed.startsWith("image://"))
          return trimmed;
        if (trimmed.startsWith("/"))
          return "file://" + trimmed;
      }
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

  function hasExpandableMessage(notif, isTruncated = false, isExpanded = false): bool {
    const msg = inlineMessage(notif);
    if (msg.length === 0)
      return false;
    const bodyText = notif && notif.body ? notif.body : "";
    return isTruncated || isExpanded || bodyText.length > 64 || msg.length > 72;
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

  function isCritical(notif): bool {
    try {
      return Boolean(notif && notif.urgency === 2);
    } catch (e) {
      return false;
    }
  }

  function popupTimeoutMs(notif): int {
    const defaultMs = 5000;
    try {
      if (!notif || notif.expireTimeout <= 0)
        return defaultMs;
      const ms = notif.expireTimeout > 120 ? notif.expireTimeout : notif.expireTimeout * 1000;
      return Math.max(1500, Math.min(30000, Math.round(ms)));
    } catch (e) {
      return defaultMs;
    }
  }

  function formatRelativeMs(receivedAt): string {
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
    return Math.floor(diffHr / 24) + "d";
  }
}
