pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import qs.configs

Singleton {
  id: root

  readonly property var defaultSettings: ({
      wallpaper: "",
      iconFont: "Material Symbols Rounded",
      textFont: "Inter",
      isDark: true,
      paletteSource: "matugen",
      baseRadius: 12,
      wallpaperFramePercent: 1.5,
      overviewWallpaperFramePercent: 6.0,
      layoutGap: 12,
      windowRadius: 12
    })

  property string wallpaper: defaultSettings.wallpaper
  property string iconFont: defaultSettings.iconFont
  property string textFont: defaultSettings.textFont
  property bool isDark: defaultSettings.isDark
  property string paletteSource: defaultSettings.paletteSource
  property int baseRadius: defaultSettings.baseRadius
  property real wallpaperFramePercent: defaultSettings.wallpaperFramePercent
  property real overviewWallpaperFramePercent: defaultSettings.overviewWallpaperFramePercent
  property int layoutGap: defaultSettings.layoutGap
  property int windowRadius: defaultSettings.windowRadius

  readonly property string settingsFileUrl: Directory.ready ? Directory.toFileUrl(Directory.settingsFile) : ""

  function hasValidFileViewPath(view) {
    return Boolean(Directory.ready && view && view.path && view.path.toString().length > 0);
  }

  function writeSettingsContent(content) {
    if (!hasValidFileViewPath(settingsFile))
      return;
    settingsFile.setText(content);
  }

  function applySettings(nextSettings) {
    if (!nextSettings || typeof nextSettings !== "object")
      return;

    const keys = ["wallpaper", "iconFont", "textFont", "isDark", "paletteSource", "baseRadius", "wallpaperFramePercent", "overviewWallpaperFramePercent", "layoutGap", "windowRadius"];
    for (let i = 0; i < keys.length; i++) {
      const key = keys[i];
      if (key in nextSettings && root[key] !== nextSettings[key]) {
        root[key] = nextSettings[key];
      }
    }
  }

  function saveSettings(nextSettings) {
    const current = {
      wallpaper: wallpaper,
      iconFont: iconFont,
      textFont: textFont,
      isDark: isDark,
      paletteSource: paletteSource,
      baseRadius: baseRadius,
      wallpaperFramePercent: wallpaperFramePercent,
      overviewWallpaperFramePercent: overviewWallpaperFramePercent,
      layoutGap: layoutGap,
      windowRadius: windowRadius
    };
    const merged = Object.assign({}, current, (nextSettings && typeof nextSettings === "object") ? nextSettings : {});
    applySettings(merged);
    if (hasValidFileViewPath(settingsFile)) {
      writeSettingsContent(JSON.stringify(merged, null, 2) + "\n");
    }
  }

  function loadSettingsFromJson() {
    if (!hasValidFileViewPath(settingsFile))
      return;
    const raw = settingsFile.text().trim();
    if (!raw) {
      saveSettings(defaultSettings);
      return;
    }

    try {
      applySettings(JSON.parse(raw));
    } catch (e) {
      console.warn("Config: invalid settings.json, using defaults:", e);
      applySettings(defaultSettings);
    }
  }

  function handleWatchedFileChange() {
    if (!hasValidFileViewPath(settingsFile))
      return;
    settingsFile.reload();
  }

  Component.onCompleted: {
    if (hasValidFileViewPath(settingsFile)) {
      settingsFile.reload();
    }
  }

  Connections {
    target: Directory
    function onReadyChanged() {
      if (Directory.ready && root.hasValidFileViewPath(settingsFile)) {
        settingsFile.reload();
      }
    }
  }

  FileView {
    id: settingsFile
    printErrors: false
    path: root.settingsFileUrl
    watchChanges: true
    onLoaded: root.loadSettingsFromJson()
    onFileChanged: root.handleWatchedFileChange()
  }
}
