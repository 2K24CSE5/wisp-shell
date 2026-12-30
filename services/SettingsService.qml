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
  readonly property var toastPositionOptions: [

    {
      value: "top-left",
      label: "Top Left"
    },

    {
      value: "top-right",
      label: "Top Right"
    },

    {
      value: "bottom-left",
      label: "Bottom Left"
    },

    {
      value: "bottom-right",
      label: "Bottom Right"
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

    function setToastPosition(position: string): void {
      root.setToastPosition(position);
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

  function close() {
    isOpen = false;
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

  function toggleLauncherCalculator() {
    Config.saveSettings({
      launcherCalculator: !Config.launcherCalculator
    });
  }

  function toggleLauncherShellCommands() {
    Config.saveSettings({
      launcherShellCommands: !Config.launcherShellCommands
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

  function setToastPosition(position) {
    if (typeof position !== "string")
      return;
    const normalized = position.trim().toLowerCase();
    const validPositions = ["top-left", "top-right", "bottom-left", "bottom-right"];
    if (validPositions.indexOf(normalized) === -1)
      return;
    Config.saveSettings({
      toastPosition: normalized
    });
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
