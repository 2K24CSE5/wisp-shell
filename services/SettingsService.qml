pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import qs.configs
import qs.services

Singleton {
  id: root

  property bool isOpen: false
  property int activeTab: 0
  property int pendingTab: 0
  property bool tabSwapping: false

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
      icon: "view_quilt",
      source: Qt.resolvedUrl("../modules/settings/NiriTab.qml")
    },
    {
      id: "widgets",
      title: "Widgets",
      icon: "widgets",
      source: Qt.resolvedUrl("../modules/settings/WidgetsTab.qml")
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
      id: "power",
      title: "Power",
      icon: "bolt",
      source: Qt.resolvedUrl("../modules/settings/PowerTab.qml")
    }
  ]

  signal tabSwapRequested(int nextIndex)
  signal tabCommitRequested(int nextIndex)

  function open() {
    isOpen = true;
  }

  function close() {
    isOpen = false;
  }

  function toggle() {
    isOpen = !isOpen;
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

  function toggleLauncherShowTooltips() {
    Config.saveSettings({
      launcherShowTooltips: !Config.launcherShowTooltips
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

  function toggleAlwaysShowWidgets() {
    Config.saveSettings({
      alwaysShowWidgets: !Config.alwaysShowWidgets
    });
  }

  function setWidgetsPosition(position) {
    if (typeof position !== "string")
      return;
    const normalized = position.trim().toLowerCase();
    if (normalized !== "top" && normalized !== "bottom")
      return;
    Config.saveSettings({
      widgetsPosition: normalized
    });
  }

  function toggleWidgetsPosition() {
    setWidgetsPosition(Config.widgetsPosition === "top" ? "bottom" : "top");
  }

  function setDoNotDisturb(enabled) {
    Config.saveSettings({
      doNotDisturb: Boolean(enabled)
    });
  }

  function toggleDoNotDisturb() {
    setDoNotDisturb(!Config.doNotDisturb);
  }

  function toggleDndOnFullscreen() {
    Config.saveSettings({
      dndOnFullscreen: !Config.dndOnFullscreen
    });
  }

  function setToastTimeout(seconds) {
    const parsed = Math.round(Number(seconds));
    if (!Number.isFinite(parsed))
      return;
    Config.saveSettings({
      toastTimeout: Math.max(2, Math.min(30, parsed))
    });
  }

  function setMaxVisibleToasts(count) {
    const parsed = Math.round(Number(count));
    if (!Number.isFinite(parsed))
      return;
    Config.saveSettings({
      maxVisibleToasts: Math.max(1, Math.min(8, parsed))
    });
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

  function resetSettings() {
    Config.saveSettings(Config.defaultSettings);
  }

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

    function toggleAlwaysShowWidgets(): void {
      root.toggleAlwaysShowWidgets();
    }

    function toggleWidgetsPosition(): void {
      root.toggleWidgetsPosition();
    }

    function toggleDoNotDisturb(): void {
      root.toggleDoNotDisturb();
    }

    function toggleDndOnFullscreen(): void {
      root.toggleDndOnFullscreen();
    }

    function setToastTimeout(seconds: int): void {
      root.setToastTimeout(seconds);
    }

    function setMaxVisibleToasts(count: int): void {
      root.setMaxVisibleToasts(count);
    }

    function setToastPosition(position: string): void {
      root.setToastPosition(position);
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
}
