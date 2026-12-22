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

  function setIconFont(fontName) {
    if (typeof fontName !== "string")
      return;
    const trimmed = fontName.trim();
    if (trimmed.length === 0)
      return;
    Config.saveSettings({
      iconFont: trimmed
    });
  }

  function setTextFont(fontName) {
    if (typeof fontName !== "string")
      return;
    const trimmed = fontName.trim();
    if (trimmed.length === 0)
      return;
    Config.saveSettings({
      textFont: trimmed
    });
  }

  function setBaseRadius(radius) {
    const parsed = Math.round(Number(radius));
    if (!Number.isFinite(parsed) || parsed < 0)
      return;
    Config.saveSettings({
      baseRadius: parsed
    });
  }

  function setWindowRadius(radius) {
    const parsed = Math.round(Number(radius));
    if (!Number.isFinite(parsed) || parsed < 0)
      return;
    Config.saveSettings({
      windowRadius: parsed
    });
  }

  function setLayoutGap(gap) {
    const parsed = Math.round(Number(gap));
    if (!Number.isFinite(parsed) || parsed < 0)
      return;
    Config.saveSettings({
      layoutGap: parsed
    });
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
