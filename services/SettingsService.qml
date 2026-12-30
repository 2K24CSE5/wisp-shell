pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import qs.configs
import qs.services

Singleton {
  id: root
  property bool isOpen: false
  property rect anchorRect: Qt.rect(0, 0, 0, 0)
  property int activeTab: 0
  property int pendingTab: 0
  property bool tabSwapping: false
  property var tabSubViews: ({})
  property string overlayViewSource: ""
  property bool searchOpen: false
  property string searchQuery: ""
  property string highlightedSettingKey: ""
  readonly property bool searching: searchQuery.trim().length > 0
  readonly property bool activeTabHasSubView: overlayViewSource.length > 0 || Boolean(tabs[activeTab] && tabSubViews[tabs[activeTab].id])
  readonly property var tabs: [

    {
      id: "appearance",
      title: "Appearance",
      icon: "palette",
      source: Qt.resolvedUrl("../modules/settings/AppearanceTab.qml")
    },

    {
      id: "niri",
      title: "Niri",
      icon: "local_fire_department",
      source: Qt.resolvedUrl("../modules/settings/NiriTab.qml")
    },

    {
      id: "launcher",
      title: "Launcher",
      icon: "apps",
      source: Qt.resolvedUrl("../modules/settings/LauncherTab.qml")
    },

    {
      id: "notification",
      title: "Notification",
      icon: "notifications",
      source: Qt.resolvedUrl("../modules/settings/NotificationTab.qml")
    },

    {
      id: "calendar",
      title: "Calendar",
      icon: "calendar_today",
      source: Qt.resolvedUrl("../modules/settings/CalendarTab.qml")
    },

    {
      id: "power",
      title: "Power",
      icon: "bolt",
      source: Qt.resolvedUrl("../modules/settings/PowerTab.qml")
    }

  ]
  signal tabSwapRequested(int nextIndex)
  signal tabCommitRequested(int nextIndex)
  readonly property var keybindModifierNames: ["Mod", "Ctrl", "Alt", "Shift"]
  property string keybindEditingId: ""
  property var keybindDraftMods: []
  property string keybindDraftKey: ""
  property string keybindFeedbackText: ""
  readonly property var paletteSourceOptions: [

    {
      value: "matugen",
      label: "Dynamic"
    },

    {
      value: "builtin",
      label: "Preset"
    },

    {
      value: "custom",
      label: "Custom"
    }

  ]
  readonly property var launcherLayoutOptions: [

    {
      value: "grid",
      label: "Grid",
      icon: "grid_view"
    },

    {
      value: "list",
      label: "List",
      icon: "view_list"
    }

  ]
  readonly property var idleAutoLockOptions: [
    { value: 0, label: "Off" },
    { value: 1, label: "1m" },
    { value: 2, label: "2m" },
    { value: 5, label: "5m" },
    { value: 10, label: "10m" },
    { value: 15, label: "15m" },
    { value: 20, label: "20m" },
    { value: 30, label: "30m" },
    { value: 45, label: "45m" },
    { value: 60, label: "1hr" },
    { value: 120, label: "2hr" },
    { value: 180, label: "3hr" }
  ]
  readonly property var idleFadePeriodOptions: [
    { value: 0, label: "Off" },
    { value: 1, label: "1s" },
    { value: 2, label: "2s" },
    { value: 3, label: "3s" },
    { value: 5, label: "5s" },
    { value: 8, label: "8s" },
    { value: 10, label: "10s" },
    { value: 15, label: "15s" },
    { value: 20, label: "20s" },
    { value: 30, label: "30s" }
  ]
  readonly property var idleAutoSuspendOptions: [
    { value: 0, label: "Off" },
    { value: 5, label: "5m" },
    { value: 10, label: "10m" },
    { value: 15, label: "15m" },
    { value: 20, label: "20m" },
    { value: 30, label: "30m" },
    { value: 45, label: "45m" },
    { value: 60, label: "1hr" },
    { value: 120, label: "2hr" },
    { value: 180, label: "3hr" }
  ]
  property bool restarting: false

  property IpcHandler settingsIpc: IpcHandler {
    target: "settings"

    function open(): void {
      root.open();
    }

    function close(): void {
      root.close();
    }

    function toggle(): void {
      root.toggle();
    }

    function setTab(index: int): void {
      root.selectTab(index, false);
    }

    function setWallpaper(path: string): void {
      root.setWallpaper(path);
    }

    function togglePaletteMode(): void {
      root.togglePaletteMode();
    }

    function togglePaletteSource(): void {
      root.togglePaletteSource();
    }

    function setIconFont(fontName: string): void {
      root.setIconFont(fontName);
    }

    function setTextFont(fontName: string): void {
      root.setTextFont(fontName);
    }

    function setBaseRadius(radius: int): void {
      root.setBaseRadius(radius);
    }

    function setWindowRadius(radius: int): void {
      root.setWindowRadius(radius);
    }

    function setLayoutGap(gap: int): void {
      root.setLayoutGap(gap);
    }

    function toggleOpenWindowMaximized(): void {
      root.toggleOpenWindowMaximized();
    }

    function toggleFocusRing(): void {
      root.toggleFocusRing();
    }

    function setFocusRingWidth(width: int): void {
      root.setFocusRingWidth(width);
    }

    function toggleClock24Hour(): void {
      root.toggleClock24Hour();
    }

    function toggleDoNotDisturb(): void {
      root.toggleDoNotDisturb();
    }

    function toggleSaveNotificationHistory(): void {
      root.toggleSaveNotificationHistory();
    }

    function setNotificationHistoryLimit(limit: int): void {
      root.setNotificationHistoryLimit(limit);
    }

    function toggleNotificationSound(): void {
      root.toggleNotificationSound();
    }

    function setBatteryLowThreshold(value: int): void {
      root.setBatteryLowThreshold(value);
    }

    function setBatteryWarningThreshold(value: int): void {
      root.setBatteryWarningThreshold(value);
    }

    function toggleLowBatteryNotification(): void {
      root.toggleLowBatteryNotification();
    }

    function reset(): void {
      root.resetSettings();
    }
  }

  function open() {
    anchorRect = Qt.rect(0, 0, 0, 0);
    isOpen = true;
  }

  function toggleFromWidget(rect) {
    if (isOpen) {
      close();
    } else {
      anchorRect = rect;
      isOpen = true;
    }
  }

  readonly property var searchIndex: [
    { tabIndex: 0, icon: "wallpaper", title: "Wallpaper", subtitle: "Choose a wallpaper", keywords: "background image picture", match: "Wallpaper", available: true },
    { tabIndex: 0, icon: "palette", title: "Palette Source", subtitle: "Choose where colors come from", keywords: "theme accent scheme matugen dynamic preset custom colors", match: "Palette Source", available: true },
    { tabIndex: 0, icon: "dark_mode", title: "Palette Mode", subtitle: "Switch between dark and light palette", keywords: "dark light appearance theme mode", match: "Palette Mode", available: true },
    { tabIndex: 0, icon: "rounded_corner", title: "Corner Radius", subtitle: "Choose a roundness for the shell", keywords: "roundness corners shell", match: "Corner Radius", available: true },
    { tabIndex: 1, icon: "open_in_full", title: "Window Maximized", subtitle: "Open new windows maximized by default", keywords: "niri window tile maximize", match: "Window Maximized", available: true },
    { tabIndex: 1, icon: "space_bar", title: "Gaps", subtitle: "Adjust the spacing around windows", keywords: "niri margin padding gap", match: "Gaps", available: true },
    { tabIndex: 1, icon: "rounded_corner", title: "Corner Radius", subtitle: "Adjust the corner radius of windows", keywords: "niri window roundness corners", match: "Corner Radius", available: true },
    { tabIndex: 1, icon: "crop_square", title: "Focus Ring", subtitle: "Highlight the active window", keywords: "niri border highlight", match: "Focus Ring", available: true },
    { tabIndex: 1, icon: "line_weight", title: "Focus Ring Width", subtitle: "Adjust the thickness of the focus ring", keywords: "niri border thickness", match: "Focus Ring Width", available: Config.focusRingEnabled },
    { tabIndex: 1, icon: "keyboard", title: "Configure Keybinds", subtitle: "Customize keyboard shortcuts", keywords: "niri shortcuts hotkeys bindings", match: "Configure Keybinds", available: true },
    { tabIndex: 2, icon: "grid_view", title: "View Mode", subtitle: "Display apps as a grid or list", keywords: "launcher layout grid list", match: "View Mode", available: true },
    { tabIndex: 2, icon: "view_column", title: "Grid Columns", subtitle: "Number of apps per row in grid mode", keywords: "launcher columns apps", match: "Grid Columns", available: Config.launcherLayout === "grid" },
    { tabIndex: 2, icon: "history", title: "Sort by Recent", subtitle: "Float frequently launched apps to the top", keywords: "launcher usage history", match: "Sort by Recent", available: true },
    { tabIndex: 2, icon: "delete_sweep", title: "Clear Launch History", subtitle: "Clear all tracked launcher apps", keywords: "launcher history reset", match: "Clear Launch History", available: true },
    { tabIndex: 3, icon: "notifications_off", title: "Do Not Disturb", subtitle: "Silence incoming notification toasts", keywords: "dnd mute quiet", match: "Do Not Disturb", available: true },
    { tabIndex: 3, icon: "volume_up", title: "Notification Sound", subtitle: "Play a chime on incoming notifications", keywords: "audio alert chime", match: "Notification Sound", available: true },
    { tabIndex: 3, icon: "history", title: "Save History", subtitle: "Keep dismissed notifications on disk", keywords: "notification log history", match: "Save History", available: true },
    { tabIndex: 3, icon: "format_list_numbered", title: "History Limit", subtitle: "Maximum dismissed notifications to keep", keywords: "notification history max", match: "History Limit", available: Config.saveNotificationHistory },
    { tabIndex: 3, icon: "delete_sweep", title: "Clear History", subtitle: "Clear saved notification history", keywords: "notification delete reset", match: "Clear History", available: true },
    { tabIndex: 4, icon: "schedule", title: "Clock Format", subtitle: "Display time in 12-hour or 24-hour format", keywords: "calendar time am pm 24", match: "Clock Format", available: true },
    { tabIndex: 5, icon: "bolt", title: "Power Profile", subtitle: "Power Saver, Balanced, or Performance", keywords: "battery cpu mode performance saver balanced", match: "Power Profile", available: true },
    { tabIndex: 5, icon: "notifications_active", title: "Low Battery Notification", subtitle: "Notify when battery drops below threshold", keywords: "battery alert warning", match: "Low Battery Notification", available: BatteryService.available },
    { tabIndex: 5, icon: "battery_alert", title: "Low Battery Threshold", subtitle: "Percentage where battery shows as low", keywords: "battery percent", match: "Low Battery Threshold", available: BatteryService.available },
    { tabIndex: 5, icon: "battery_3_bar", title: "Warning Threshold", subtitle: "Percentage where battery shows as warning", keywords: "battery percent warning", match: "Warning Threshold", available: BatteryService.available },
    { tabIndex: 5, icon: "timer", title: "Auto Lock Timer", subtitle: "Lock the screen after a period of inactivity", keywords: "idle timeout screen", match: "Auto Lock Timer", available: true },
    { tabIndex: 5, icon: "timelapse", title: "Lock Fade Period", subtitle: "Fade to black before locking the screen", keywords: "idle dim animation", match: "Lock Fade Period", available: Config.idleAutoLockMinutes > 0 },
    { tabIndex: 5, icon: "bedtime", title: "Auto Suspend", subtitle: "Suspend the system after a period of inactivity", keywords: "idle sleep", match: "Auto Suspend", available: true },
    { tabIndex: 5, icon: "lock_person", title: "Lock on Suspend", subtitle: "Lock the screen before suspending or closing the lid", keywords: "lid sleep hibernate", match: "Lock on Suspend", available: true }
  ]

  readonly property var searchResults: {
    const q = searchQuery.trim().toLowerCase();
    if (q.length === 0)
      return [];
    const out = [];
    for (let i = 0; i < searchIndex.length; i++) {
      const entry = searchIndex[i];
      if (!entry.available)
        continue;
      const tabTitle = tabs[entry.tabIndex] ? tabs[entry.tabIndex].title : "";
      const hay = (entry.title + " " + entry.subtitle + " " + tabTitle + " " + entry.keywords).toLowerCase();
      if (hay.indexOf(q) !== -1) {
        out.push({
          tabIndex: entry.tabIndex,
          tabTitle: tabTitle,
          icon: entry.icon,
          title: entry.title,
          subtitle: entry.subtitle,
          match: entry.match || entry.title
        });
      }
    }
    return out;
  }

  function openSearch() {
    searchOpen = true;
  }

  function closeSearch() {
    searchOpen = false;
    searchQuery = "";
  }

  function toggleSearch() {
    if (searchOpen)
      closeSearch();
    else
      openSearch();
  }

  function setSearchQuery(query) {
    searchQuery = String(query || "");
  }

  function clearSearch() {
    searchQuery = "";
  }

  function openSearchResult(item) {
    if (!item || typeof item.tabIndex !== "number")
      return;
    closeSearch();
    highlightedSettingKey = String(item.match || item.title || "");
    highlightClearTimer.restart();
    selectTab(item.tabIndex, false);
  }

  Timer {
    id: highlightClearTimer
    interval: 550
    repeat: false
    onTriggered: root.highlightedSettingKey = ""
  }

  function close() {
    isOpen = false;
    closeSearch();
  }

  function toggle() {
    isOpen ? close() : open();
  }

  function setTabSubView(tabId, source) {
    if (!tabId)
      return;
    const next = Object.assign({}, root.tabSubViews);
    const val = source ? source.toString() : "";
    if (val.length > 0)
      next[tabId] = val;
    else
      delete next[tabId];
    root.tabSubViews = next;
  }

  function tabSubView(tabId) {
    if (!tabId || !root.tabSubViews[tabId])
      return "";
    return root.tabSubViews[tabId];
  }

  function openOverlayView(source) {
    overlayViewSource = source ? source.toString() : "";
  }

  function closeOverlayView() {
    overlayViewSource = "";
  }

  function goBack() {
    if (overlayViewSource.length > 0) {
      overlayViewSource = "";
      return;
    }
    if (root.tabs[root.activeTab])
      root.setTabSubView(root.tabs[root.activeTab].id, "");
  }

  function selectTab(nextIndex, immediate) {
    if (nextIndex < 0 || nextIndex >= tabs.length)
      return;

    if (immediate) {
      tabSwapTimer.stop();
      tabSwapping = false;
      activeTab = nextIndex;
      pendingTab = nextIndex;
      return;
    }

    if (nextIndex === activeTab && !tabSwapping)
      return;

    pendingTab = nextIndex;
    tabSwapping = true;
    tabSwapRequested(nextIndex);
    tabSwapTimer.restart();
  }

  function commitPendingTab() {
    activeTab = pendingTab;
    tabCommitRequested(pendingTab);
  }

  function finishTabSwap() {
    tabSwapping = false;
  }

  function setWallpaper(path) {
    if (typeof path !== "string")
      return;
    WallpaperService.setWallpaper(path);
  }

  function togglePaletteMode() {
    Config.saveSettings({
      paletteMode: Config.paletteMode === "light" ? "dark" : "light"
    });
  }

  function setPaletteSource(source) {
    if (typeof source !== "string")
      return;
    const normalized = source.trim().toLowerCase();
    const validSources = ["builtin", "matugen", "custom"];
    if (validSources.indexOf(normalized) === -1)
      return;
    Config.saveSettings({
      paletteSource: normalized
    });
  }

  function togglePaletteSource() {
    setPaletteSource(Config.paletteSource === "matugen" ? "builtin" : "matugen");
  }

  function setPalettePreset(preset) {
    if (typeof preset !== "string")
      return;
    const normalized = preset.trim().toLowerCase();
    if (!Palettes.isValidPreset(normalized))
      return;
    Config.saveSettings({
      paletteSource: "builtin",
      palettePreset: normalized,
      paletteAccent: ""
    });
  }

  function setPaletteScheme(scheme) {
    if (typeof scheme !== "string")
      return;
    const normalized = scheme.trim().toLowerCase();
    if (!Palettes.isValidMatugenScheme(normalized))
      return;
    Config.saveSettings({
      paletteScheme: normalized
    });
  }

  function setPaletteSourceColorIndex(index) {
    const parsed = Math.round(Number(index));
    if (!Number.isFinite(parsed))
      return;
    Config.saveSettings({
      paletteSourceColorIndex: Math.max(0, Math.min(4, parsed))
    });
  }

  function setPaletteAccent(hexValue) {
    if (typeof hexValue !== "string")
      return;
    const normalized = hexValue.trim().toLowerCase();
    if (normalized.length > 0 && !/^#[0-9a-f]{6}$/.test(normalized))
      return;
    Config.saveSettings({
      paletteSource: "builtin",
      paletteAccent: normalized
    });
  }

  function setCustomColor(tokenKey, hexValue) {
    if (typeof tokenKey !== "string" || typeof hexValue !== "string")
      return;
    if (Theme.paletteKeys.indexOf(tokenKey) === -1)
      return;
    const normalizedHex = hexValue.trim().toLowerCase();
    if (!/^#[0-9a-f]{6}$/.test(normalizedHex))
      return;

    const mode = Config.paletteMode === "light" ? "light" : "dark";
    const existing = (Config.paletteCustom && typeof Config.paletteCustom === "object") ? Config.paletteCustom : {};
    const nextDark = Object.assign({}, existing.dark || {});
    const nextLight = Object.assign({}, existing.light || {});
    const baseScheme = Theme.activeScheme;

    if (Config.paletteSource !== "custom") {
      const target = mode === "light" ? nextLight : nextDark;
      for (let i = 0; i < Theme.paletteKeys.length; i++) {
        const key = Theme.paletteKeys[i];
        target[key] = String(baseScheme[key]).toLowerCase();
      }
    }

    if (mode === "light")
      nextLight[tokenKey] = normalizedHex;
    else
      nextDark[tokenKey] = normalizedHex;

    Config.saveSettings({
      paletteSource: "custom",
      paletteCustom: {
        dark: nextDark,
        light: nextLight
      }
    });
  }

  function resetCustomColor(tokenKey) {
    if (typeof tokenKey !== "string" || Theme.paletteKeys.indexOf(tokenKey) === -1)
      return;
    const mode = Config.paletteMode === "light" ? "light" : "dark";
    const existing = (Config.paletteCustom && typeof Config.paletteCustom === "object") ? Config.paletteCustom : {};
    const nextDark = Object.assign({}, existing.dark || {});
    const nextLight = Object.assign({}, existing.light || {});
    if (mode === "light")
      delete nextLight[tokenKey];
    else
      delete nextDark[tokenKey];
    Config.saveSettings({
      paletteCustom: {
        dark: nextDark,
        light: nextLight
      }
    });
  }

  function copyPresetToCustom(presetId) {
    if (!Palettes.isValidPreset(presetId))
      return;
    const mode = Config.paletteMode === "light" ? "light" : "dark";
    const existing = (Config.paletteCustom && typeof Config.paletteCustom === "object") ? Config.paletteCustom : {};
    let nextDark = Object.assign({}, existing.dark || {});
    let nextLight = Object.assign({}, existing.light || {});
    const sourceScheme = Palettes.schemes[presetId][mode];
    const copied = {};
    for (let i = 0; i < Theme.paletteKeys.length; i++) {
      const key = Theme.paletteKeys[i];
      copied[key] = String(sourceScheme[key]).toLowerCase();
    }
    if (mode === "light")
      nextLight = copied;
    else
      nextDark = copied;
    Config.saveSettings({
      paletteSource: "custom",
      paletteCustom: {
        dark: nextDark,
        light: nextLight
      }
    });
  }

  function findOptionLabel(options, value, fallback) {
    if (!Array.isArray(options))
      return fallback;
    for (let i = 0; i < options.length; i++) {
      if (options[i].value === value)
        return options[i].label;
    }
    return fallback;
  }

  function colorHex(key) {
    const scheme = Theme.activeScheme;
    if (!scheme || !(key in scheme))
      return "000000";
    return String(scheme[key]).replace("#", "").toLowerCase();
  }

  function hasCustomOverride(key) {
    const mode = Config.paletteMode === "light" ? "light" : "dark";
    const overrides = (Config.paletteCustom && typeof Config.paletteCustom === "object") ? Config.paletteCustom[mode] : null;
    if (!overrides || !(key in overrides))
      return false;
    const baseHex = String(Palettes.defaultPalette[mode][key]).toLowerCase();
    return String(overrides[key]).toLowerCase() !== baseHex;
  }

  function hasAnyCustomOverride() {
    const mode = Config.paletteMode === "light" ? "light" : "dark";
    const overrides = (Config.paletteCustom && typeof Config.paletteCustom === "object") ? Config.paletteCustom[mode] : null;
    if (!overrides)
      return false;
    return Object.keys(overrides).length > 0;
  }

  function resetCustomPalette() {
    const mode = Config.paletteMode === "light" ? "light" : "dark";
    const existing = (Config.paletteCustom && typeof Config.paletteCustom === "object") ? Config.paletteCustom : {};
    const nextDark = mode === "dark" ? {} : Object.assign({}, existing.dark || {});
    const nextLight = mode === "light" ? {} : Object.assign({}, existing.light || {});
    Config.saveSettings({
      paletteSource: "custom",
      paletteCustom: {
        dark: nextDark,
        light: nextLight
      }
    });
  }

  function setTrimmedString(key, value) {
    if (typeof value !== "string")
      return;
    const trimmed = value.trim();
    if (trimmed.length === 0)
      return;
    const update = {};
    update[key] = trimmed;
    Config.saveSettings(update);
  }

  function setNonNegativeInt(key, value) {
    const parsed = Math.round(Number(value));
    if (!Number.isFinite(parsed) || parsed < 0)
      return;
    const update = {};
    update[key] = parsed;
    Config.saveSettings(update);
  }

  function setIconFont(fontName) {
    setTrimmedString("iconFont", fontName);
  }

  function setTextFont(fontName) {
    setTrimmedString("textFont", fontName);
  }

  function setBaseRadius(radius) {
    setNonNegativeInt("baseRadius", radius);
  }

  function setWindowRadius(radius) {
    setNonNegativeInt("windowRadius", radius);
  }

  function setLayoutGap(gap) {
    setNonNegativeInt("layoutGap", gap);
  }

  function toggleOpenWindowMaximized() {
    Config.saveSettings({
      openWindowMaximized: !Config.openWindowMaximized
    });
  }

  function toggleFocusRing() {
    Config.saveSettings({
      focusRingEnabled: !Config.focusRingEnabled
    });
  }

  function setFocusRingWidth(width) {
    const parsed = Math.round(Number(width));
    if (!Number.isFinite(parsed))
      return;
    Config.saveSettings({
      focusRingWidth: Math.max(1, Math.min(10, parsed))
    });
  }

  function setKeybind(actionId, combo) {
    if (!Keybinds.isValidId(actionId) || typeof combo !== "string")
      return;
    const trimmed = combo.trim();
    if (!Keybinds.isValidCombo(trimmed))
      return;
    const item = Keybinds.findItem(actionId);
    const existing = (Config.keybinds && typeof Config.keybinds === "object") ? Config.keybinds : {};
    const next = Object.assign({}, existing);
    if (item && trimmed === item.defaultKeys)
      delete next[actionId];
    else
      next[actionId] = trimmed;
    Config.saveSettings({
      keybinds: next
    });
  }

  function resetKeybind(actionId) {
    if (!Keybinds.isValidId(actionId))
      return;
    const existing = (Config.keybinds && typeof Config.keybinds === "object") ? Config.keybinds : {};
    const next = Object.assign({}, existing);
    delete next[actionId];
    Config.saveSettings({
      keybinds: next
    });
  }

  function openKeybindEditor(actionId) {
    if (keybindEditingId === actionId) {
      closeKeybindEditor();
      return;
    }
    const combo = Keybinds.keysFor(actionId);
    const parts = combo.split("+").filter(p => p.length > 0);
    const mods = [];
    let key = "";
    for (let i = 0; i < parts.length; i++) {
      if (keybindModifierNames.indexOf(parts[i]) !== -1)
        mods.push(parts[i]);
      else
        key = parts[i];
    }
    keybindEditingId = actionId;
    keybindDraftMods = mods;
    keybindDraftKey = key;
    keybindFeedbackText = "";
  }

  function closeKeybindEditor() {
    keybindEditingId = "";
    keybindFeedbackText = "";
  }

  function toggleKeybindModifier(modName) {
    const next = keybindDraftMods.slice();
    const idx = next.indexOf(modName);
    if (idx === -1)
      next.push(modName);
    else
      next.splice(idx, 1);
    keybindDraftMods = next;
    keybindFeedbackText = "";
  }

  function setKeybindDraftKey(keyName) {
    keybindDraftKey = keyName;
    keybindFeedbackText = "";
  }

  function saveKeybindDraft() {
    if (keybindEditingId.length === 0)
      return;
    const key = keybindDraftKey.trim();
    const ordered = [];
    for (let i = 0; i < keybindModifierNames.length; i++) {
      if (keybindDraftMods.indexOf(keybindModifierNames[i]) !== -1)
        ordered.push(keybindModifierNames[i]);
    }
    if (key.length > 0)
      ordered.push(key);
    const combo = key.length > 0 ? ordered.join("+") : "";
    if (!Keybinds.isValidCombo(combo)) {
      keybindFeedbackText = "Use Mod, Ctrl, or Alt with a key";
      return;
    }
    const conflict = Keybinds.findConflict(combo, keybindEditingId);
    if (conflict) {
      keybindFeedbackText = Keybinds.displayKeys(combo) + " used by " + conflict.title;
      return;
    }
    setKeybind(keybindEditingId, combo);
    closeKeybindEditor();
  }

  function resetAllKeybinds() {
    Config.saveSettings({
      keybinds: {}
    });
  }

  function setLauncherLayout(layout) {
    if (typeof layout !== "string")
      return;
    const normalized = layout.trim().toLowerCase();
    if (normalized !== "grid" && normalized !== "list")
      return;
    Config.saveSettings({
      launcherLayout: normalized
    });
  }

  function setLauncherColumns(count) {
    const parsed = Math.round(Number(count));
    if (!Number.isFinite(parsed))
      return;
    Config.saveSettings({
      launcherColumns: Math.max(2, Math.min(6, parsed))
    });
  }

  function toggleLauncherSortByRecent() {
    Config.saveSettings({
      launcherSortByRecent: !Config.launcherSortByRecent
    });
  }

  function resetLauncherUsage() {
    Config.saveSettings({
      launcherUsage: {}
    });
  }

  function toggleClock24Hour() {
    Config.saveSettings({
      clock24Hour: !Config.clock24Hour
    });
  }

  function setDoNotDisturb(enabled) {
    Config.saveSettings({
      doNotDisturb: Boolean(enabled)
    });
  }

  function toggleDoNotDisturb() {
    setDoNotDisturb(!Config.doNotDisturb);
  }

  function toggleSaveNotificationHistory() {
    Config.saveSettings({
      saveNotificationHistory: !Config.saveNotificationHistory
    });
  }

  function setNotificationHistoryLimit(limit) {
    const parsed = Math.round(Number(limit));
    if (!Number.isFinite(parsed))
      return;
    Config.saveSettings({
      notificationHistoryLimit: Math.max(10, Math.min(100, parsed))
    });
  }

  function toggleNotificationSound() {
    Config.saveSettings({
      notificationSound: !Config.notificationSound
    });
  }

  function setBatteryLowThreshold(value) {
    const parsed = Math.round(Number(value));
    if (!Number.isFinite(parsed))
      return;
    const clamped = Math.max(5, Math.min(50, parsed));
    const update = {
      batteryLowThreshold: clamped
    };
    if (Config.batteryWarningThreshold < clamped)
      update.batteryWarningThreshold = clamped;
    Config.saveSettings(update);
  }

  function setBatteryWarningThreshold(value) {
    const parsed = Math.round(Number(value));
    if (!Number.isFinite(parsed))
      return;
    const clamped = Math.max(10, Math.min(80, parsed));
    const update = {
      batteryWarningThreshold: clamped
    };
    if (Config.batteryLowThreshold > clamped)
      update.batteryLowThreshold = clamped;
    Config.saveSettings(update);
  }

  function toggleLowBatteryNotification() {
    Config.saveSettings({
      lowBatteryNotification: !Config.lowBatteryNotification
    });
  }

  function setIdleAutoLockMinutes(value) {
    const parsed = Math.round(Number(value));
    if (!Number.isFinite(parsed))
      return;
    Config.saveSettings({
      idleAutoLockMinutes: Math.max(0, Math.min(180, parsed))
    });
  }

  function setIdleFadeSeconds(value) {
    const parsed = Math.round(Number(value));
    if (!Number.isFinite(parsed))
      return;
    Config.saveSettings({
      idleFadeSeconds: Math.max(0, Math.min(60, parsed))
    });
  }

  function setIdleSuspendMinutes(value) {
    const parsed = Math.round(Number(value));
    if (!Number.isFinite(parsed))
      return;
    Config.saveSettings({
      idleSuspendMinutes: Math.max(0, Math.min(180, parsed))
    });
  }

  function toggleLockOnSuspend() {
    Config.saveSettings({
      lockOnSuspend: !Config.lockOnSuspend
    });
  }

  function resetSettings() {
    Config.saveSettings(Config.defaultSettings);
  }

  function restartShell() {
    if (restarting)
      return;
    restarting = true;
    close();
    if (NiriService.overviewOpen)
      NiriService.closeOverview();
    restartTimer.restart();
  }

  Timer {
    id: tabSwapTimer
    interval: Math.max(40, Math.round(Motion.durationMicro * 0.85))
    repeat: false
    onTriggered: {
      root.commitPendingTab();
      tabFinishTimer.restart();
    }
  }

  Timer {
    id: tabFinishTimer
    interval: Motion.durationShort
    repeat: false
    onTriggered: root.finishTabSwap()
  }

  Timer {
    id: restartTimer
    interval: Motion.durationMedium + 60
    repeat: false
    onTriggered: {
      Quickshell.execDetached(["sh", "-c", "qs -c wisp-shell kill; qs -c wisp-shell -d"]);
    }
  }
}
