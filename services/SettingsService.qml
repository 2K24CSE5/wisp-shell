pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import qs.configs
import qs.services

Singleton {
  id: root

  property bool isOpen: false

  function open() {
    isOpen = true;
  }

  function close() {
    isOpen = false;
  }

  function toggle() {
    isOpen = !isOpen;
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
    const validSources = ["default", "dynamic"];
    if (validSources.indexOf(normalized) === -1)
      return;
    Config.saveSettings({
      paletteSource: normalized
    });
  }

  function togglePaletteSource() {
    setPaletteSource(Config.paletteSource === "dynamic" ? "default" : "dynamic");
  }

  function _setTrimmedString(key, value) {
    if (typeof value !== "string")
      return;
    const trimmed = value.trim();
    if (trimmed.length === 0)
      return;
    const update = {};
    update[key] = trimmed;
    Config.saveSettings(update);
  }

  function _setNonNegativeInt(key, value) {
    const parsed = Math.round(Number(value));
    if (!Number.isFinite(parsed) || parsed < 0)
      return;
    const update = {};
    update[key] = parsed;
    Config.saveSettings(update);
  }

  function setIconFont(fontName) {
    _setTrimmedString("iconFont", fontName);
  }

  function setTextFont(fontName) {
    _setTrimmedString("textFont", fontName);
  }

  function setBaseRadius(radius) {
    _setNonNegativeInt("baseRadius", radius);
  }

  function setWindowRadius(radius) {
    _setNonNegativeInt("windowRadius", radius);
  }

  function setLayoutGap(gap) {
    _setNonNegativeInt("layoutGap", gap);
  }

  function toggleOpenWindowMaximized() {
    Config.saveSettings({
      openWindowMaximized: !Config.openWindowMaximized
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

    function toggleAlwaysShowWidgets(): void {
      root.toggleAlwaysShowWidgets();
    }

    function toggleWidgetsPosition(): void {
      root.toggleWidgetsPosition();
    }

    function reset(): void {
      root.resetSettings();
    }
  }
}
