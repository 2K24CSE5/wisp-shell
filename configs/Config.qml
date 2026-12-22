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
      paletteMode: "dark",
      paletteSource: "dynamic",
      baseRadius: 12,
      layoutGap: 12,
      windowRadius: 12,
      openWindowMaximized: true,
      alwaysShowWidgets: false,
      widgetsPosition: "bottom"
    })

  property string wallpaper: defaultSettings.wallpaper
  property string iconFont: defaultSettings.iconFont
  property string textFont: defaultSettings.textFont
  property string paletteMode: defaultSettings.paletteMode
  property string paletteSource: defaultSettings.paletteSource
  property int baseRadius: defaultSettings.baseRadius
  property int layoutGap: defaultSettings.layoutGap
  property int windowRadius: defaultSettings.windowRadius
  property bool openWindowMaximized: defaultSettings.openWindowMaximized
  property bool alwaysShowWidgets: defaultSettings.alwaysShowWidgets
  property string widgetsPosition: defaultSettings.widgetsPosition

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

    const keys = ["wallpaper", "iconFont", "textFont", "paletteMode", "paletteSource", "baseRadius", "layoutGap", "windowRadius", "openWindowMaximized", "alwaysShowWidgets", "widgetsPosition"];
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
      paletteMode: paletteMode,
      paletteSource: paletteSource,
      baseRadius: baseRadius,
      layoutGap: layoutGap,
      windowRadius: windowRadius,
      openWindowMaximized: openWindowMaximized,
      alwaysShowWidgets: alwaysShowWidgets,
      widgetsPosition: widgetsPosition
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
