pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import qs.configs
import qs.services

Singleton {
  id: root

  readonly property var validPaletteSources: ["builtin", "matugen", "custom"]

  function isValidPaletteSource(source) {
    return typeof source === "string" && validPaletteSources.indexOf(source.trim().toLowerCase()) !== -1;
  }

  function setWallpaper(path) {
    if (typeof path !== "string")
      return;
    WallpaperService.setWallpaper(path);
  }

  function setDarkMode(enabled) {
    Config.saveSettings({
      isDark: Boolean(enabled)
    });
  }

  function toggleDarkMode() {
    setDarkMode(!Config.isDark);
  }

  function setPaletteSource(source) {
    if (!isValidPaletteSource(source))
      return;
    Config.saveSettings({
      paletteSource: source.trim().toLowerCase()
    });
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

  function setwindowRadius(radius) {
    const parsed = Math.round(Number(radius));
    if (!Number.isFinite(parsed) || parsed < 0)
      return;
    Config.saveSettings({
      windowRadius: parsed
    });
  }

  function setWallpaperFramePercent(percent) {
    const parsed = Number(percent);
    if (!Number.isFinite(parsed) || parsed < 0)
      return;
    Config.saveSettings({
      wallpaperFramePercent: parsed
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

  function resetSettings() {
    Config.saveSettings(Config.defaultSettings);
  }

  IpcHandler {
    target: "settings"

    function setWallpaper(path: string): void {
      root.setWallpaper(path);
    }

    function setDarkMode(enabled: bool): void {
      root.setDarkMode(enabled);
    }

    function toggleDarkMode(): void {
      root.toggleDarkMode();
    }

    function setPaletteSource(source: string): void {
      root.setPaletteSource(source);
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

    function setwindowRadius(radius: int): void {
      root.setwindowRadius(radius);
    }

    function setWallpaperFramePercent(percent: real): void {
      root.setWallpaperFramePercent(percent);
    }

    function setLayoutGap(gap: int): void {
      root.setLayoutGap(gap);
    }

    function reset(): void {
      root.resetSettings();
    }
  }
}
