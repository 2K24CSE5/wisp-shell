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
  readonly property var tabs: SettingsOptions.tabs
  signal tabSwapRequested(int nextIndex)
  signal tabCommitRequested(int nextIndex)
  readonly property var keybindModifierNames: SettingsOptions.keybindModifierNames
  property string keybindEditingId: ""
  property var keybindDraftMods: []
  property string keybindDraftKey: ""
  property string keybindDraftTrigger: "press"
  property string keybindFeedbackText: ""
  readonly property var paletteSourceOptions: SettingsOptions.paletteSourceOptions
  readonly property var launcherLayoutOptions: SettingsOptions.launcherLayoutOptions
  readonly property var idleAutoLockOptions: SettingsOptions.idleAutoLockOptions
  readonly property var idleFadePeriodOptions: SettingsOptions.idleFadePeriodOptions
  readonly property var idleAutoSuspendOptions: SettingsOptions.idleAutoSuspendOptions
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
      Config.toggle("lowBatteryNotification");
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

  readonly property var searchIndex: SettingsOptions.searchIndex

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
    const trimmed = String(fontName || "").trim();
    if (Config.themeAppsEnabled && Config.themeGtk)
      syncGtkFont(trimmed);
    if (Config.themeAppsEnabled && Config.themeQt)
      syncQtFont(trimmed);
  }

  function syncGtkFont(fontName) {
    const family = String(fontName || Config.textFont || "").trim();
    if (!family || !ThemeService.gtkAvailable)
      return;
    const safeFamily = family.replace(/'/g, "'\\''");
    gtkFontSyncProcess.command = ["sh", "-c", "cur=$(gsettings get org.gnome.desktop.interface font-name 2>/dev/null | tr -d \"'\"); sz=$(printf '%s' \"$cur\" | grep -oE '[0-9]+(\\.[0-9]+)?$' || true); [ -n \"$sz\" ] || sz=11; gsettings set org.gnome.desktop.interface font-name '" + safeFamily + " '\"$sz\""];
    gtkFontSyncProcess.running = false;
    gtkFontSyncProcess.running = true;
  }

  function syncQtFont(fontName) {
    const family = String(fontName || Config.textFont || "").trim();
    if (!family || !ThemeService.qtAvailable)
      return;
    const py = [
      "import os, re, sys",
      "fam = sys.argv[1]",
      "home = os.path.expanduser('~')",
      "for sub in ('qt6ct/qt6ct.conf', 'qt5ct/qt5ct.conf'):",
      "    p = os.path.join(home, '.config', sub)",
      "    if not os.path.isfile(p):",
      "        continue",
      "    text = open(p, encoding='utf-8').read()",
      "    m = re.search(r'(?m)^general=(.+)$', text)",
      "    if m:",
      "        parts = m.group(1).split(',')",
      "        parts[0] = fam",
      "        val = ','.join(parts)",
      "        text = re.sub(r'(?m)^general=.+$', f'general={val}', text, count=1)",
      "    elif re.search(r'(?m)^\\[Fonts\\]\\s*$', text):",
      "        text = re.sub(r'(?m)^(\\[Fonts\\]\\s*)$', f'\\\\1\\ngeneral={fam},11,-1,5,400,0,0,0,0,0,0,0,0,0,0,1', text, count=1)",
      "    else:",
      "        text = text.rstrip() + f'\\n\\n[Fonts]\\ngeneral={fam},11,-1,5,400,0,0,0,0,0,0,0,0,0,0,1\\n'",
      "    open(p, 'w', encoding='utf-8').write(text)"
    ].join("\n");
    qtFontSyncProcess.command = ["python3", "-c", py, family];
    qtFontSyncProcess.running = false;
    qtFontSyncProcess.running = true;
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

  function setKeybind(actionId, raw) {
    if (!Keybinds.isValidId(actionId) || typeof raw !== "string")
      return;
    const parsed = Keybinds.parseEntry(raw);
    if (!Keybinds.isValidCombo(parsed.combo))
      return;
    const formatted = Keybinds.formatEntry(parsed.combo, parsed.trigger);
    const item = Keybinds.findItem(actionId);
    const existing = (Config.keybinds && typeof Config.keybinds === "object") ? Config.keybinds : {};
    const next = Object.assign({}, existing);
    if (item && formatted === item.defaultKeys)
      delete next[actionId];
    else
      next[actionId] = formatted;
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
    keybindDraftTrigger = Keybinds.triggerFor(actionId);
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
    if (keyName.trim().length > 0 && keybindDraftTrigger === "release" && Keybinds.isModifierOnly(keybindDraftMods.join("+")))
      keybindDraftTrigger = "press";
    keybindFeedbackText = "";
  }

  function setKeybindDraftTrigger(trigger) {
    keybindDraftTrigger = (trigger === "release") ? "release" : "press";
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
    const combo = ordered.length > 0 ? ordered.join("+") : "";
    if (!Keybinds.isValidCombo(combo)) {
      keybindFeedbackText = "Select a key or modifier combo";
      return;
    }
    const conflict = Keybinds.findConflict(combo, keybindEditingId);
    if (conflict) {
      keybindFeedbackText = Keybinds.displayKeys(combo) + " used by " + conflict.title;
      return;
    }
    setKeybind(keybindEditingId, Keybinds.formatEntry(combo, keybindDraftTrigger));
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

  Process {
    id: gtkFontSyncProcess
  }

  Process {
    id: qtFontSyncProcess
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
