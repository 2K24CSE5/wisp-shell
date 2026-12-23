pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import qs.configs
import qs.services

Singleton {
  id: root

  readonly property var rawItems: SystemTray.items
  readonly property var items: {
    const out = [];
    const list = SystemTray.items ? SystemTray.items.values : [];
    for (let i = 0; i < list.length; i++) {
      const item = list[i];
      if (!item)
        continue;
      if (item.status === Status.Passive)
        continue;
      out.push(item);
    }
    return out;
  }

  readonly property int count: items.length
  readonly property bool available: count > 0

  property var activeMenuItem: null
  property var menuAnchorItem: null
  property rect menuAnchorRect: Qt.rect(0, 0, 0, 0)
  property var _pendingMenuItem: null
  property var _pendingAnchorItem: null
  property rect _pendingAnchorRect: Qt.rect(0, 0, 0, 0)
  readonly property bool menuOpen: activeMenuItem !== null && activeMenuItem.hasMenu && menuAnchorItem !== null

  Timer {
    id: menuSwitchTimer
    interval: Motion.durationShort + 30
    repeat: false
    onTriggered: {
      const nextItem = root._pendingMenuItem;
      const nextAnchor = root._pendingAnchorItem;
      const nextRect = root._pendingAnchorRect;
      root._pendingMenuItem = null;
      root._pendingAnchorItem = null;
      if (nextItem && nextItem.hasMenu && nextAnchor) {
        root.menuAnchorRect = nextRect;
        root.menuAnchorItem = nextAnchor;
        root.activeMenuItem = nextItem;
      }
    }
  }

  function iconSource(item): string {
    if (!item || !item.icon)
      return "";
    return item.icon;
  }

  function isSymbolic(item): bool {
    const icon = iconSource(item).toLowerCase();
    return icon.includes("symbolic");
  }

  function tooltipText(item): string {
    if (!item)
      return "";
    if (item.tooltipTitle && item.tooltipTitle.length > 0)
      return item.tooltipTitle;
    if (item.title && item.title.length > 0)
      return item.title;
    return item.id || "";
  }

  function closeOverviewIfNeeded(): void {
    if (NiriService.overviewOpen)
      NiriService.closeOverview();
  }

  function activateItem(item, anchorItem = null): void {
    if (!item)
      return;
    if (item.onlyMenu && item.hasMenu) {
      openMenu(item, anchorItem);
      return;
    }
    closeMenu();
    closeOverviewIfNeeded();
    try {
      item.activate();
    } catch (e) {}
  }

  function secondaryActivateItem(item): void {
    if (!item)
      return;
    closeMenu();
    closeOverviewIfNeeded();
    try {
      item.secondaryActivate();
    } catch (e) {}
  }

  function triggerMenuEntry(entry): void {
    if (!entry)
      return;
    const label = (entry.text || "").toLowerCase();
    const isWindowAction = label.includes("open") || label.includes("show") || label.includes("restore") || label.includes("focus") || label.includes("launch") || label.includes("settings") || label.includes("preferences");
    try {
      entry.triggered();
    } catch (e) {}
    if (isWindowAction)
      closeOverviewIfNeeded();
    Qt.callLater(() => root.closeMenu());
  }

  function openMenu(item, anchorItem = null): void {
    if (!item || !item.hasMenu || !anchorItem) {
      closeMenu();
      return;
    }
    if (root.activeMenuItem === item && root.menuAnchorItem === anchorItem) {
      closeMenu();
      return;
    }
    const pos = anchorItem.mapToItem(null, 0, 0);
    const nextRect = Qt.rect(pos.x, pos.y, anchorItem.width, anchorItem.height);

    if (root.menuOpen) {
      root._pendingMenuItem = item;
      root._pendingAnchorItem = anchorItem;
      root._pendingAnchorRect = nextRect;
      root.activeMenuItem = null;
      root.menuAnchorItem = null;
      menuSwitchTimer.restart();
      return;
    }

    menuSwitchTimer.stop();
    root._pendingMenuItem = null;
    root._pendingAnchorItem = null;
    root.menuAnchorRect = nextRect;
    root.menuAnchorItem = anchorItem;
    root.activeMenuItem = item;
  }

  function closeMenu(): void {
    menuSwitchTimer.stop();
    root._pendingMenuItem = null;
    root._pendingAnchorItem = null;
    root.activeMenuItem = null;
    root.menuAnchorItem = null;
  }
}
