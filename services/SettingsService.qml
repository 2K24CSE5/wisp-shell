pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import qs.configs
import qs.services

Singleton {
  id: root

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

  function setWallpaperFramePercent(percent) {
    const parsed = Number(percent);
    if (!Number.isFinite(parsed) || parsed < 0)
      return;
    Config.saveSettings({
      wallpaperFramePercent: parsed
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

    function setIconFont(fontName: string): void {
      root.setIconFont(fontName);
    }

    function setTextFont(fontName: string): void {
      root.setTextFont(fontName);
    }

    function setBaseRadius(radius: int): void {
      root.setBaseRadius(radius);
    }

    function setWallpaperFramePercent(percent: real): void {
      root.setWallpaperFramePercent(percent);
    }

    function reset(): void {
      root.resetSettings();
    }
  }
}
