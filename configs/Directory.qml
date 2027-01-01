pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
  id: root

  readonly property string homeDir: Quickshell.env("HOME")
  readonly property string cacheBase: Quickshell.env("XDG_CACHE_HOME") || (homeDir + "/.cache")
  readonly property string configBase: Quickshell.env("XDG_CONFIG_HOME") || (homeDir + "/.config")

  readonly property string cacheDir: cacheBase + "/wisp-shell"
  readonly property string shellDir: configBase + "/quickshell/wisp-shell"
  readonly property string niriDir: configBase + "/niri"
  readonly property string ghosttyDir: configBase + "/ghostty"
  readonly property string gtk3Dir: configBase + "/gtk-3.0"
  readonly property string gtk4Dir: configBase + "/gtk-4.0"
  readonly property string qt5ColorsDir: configBase + "/qt5ct/colors"
  readonly property string qt6ColorsDir: configBase + "/qt6ct/colors"
  readonly property string qt5ConfigFile: configBase + "/qt5ct/qt5ct.conf"
  readonly property string qt6ConfigFile: configBase + "/qt6ct/qt6ct.conf"
  readonly property string nvimDir: configBase + "/nvim"
  readonly property string nvimColorsDir: nvimDir + "/colors"
  readonly property string nvimPluginDir: nvimDir + "/plugin"
  readonly property string nvimThemeFile: nvimColorsDir + "/wisp.lua"
  readonly property string nvimLoaderFile: nvimPluginDir + "/wisp.lua"
  readonly property string nvimLegacyThemeFile: nvimDir + "/lua/plugins/wisp.lua"
  readonly property string starshipConfigFile: configBase + "/starship.toml"
  readonly property string vesktopThemesDir: homeDir + "/.var/app/dev.vencord.Vesktop/config/vesktop/themes"
  readonly property string vesktopNativeThemesDir: configBase + "/vesktop/themes"
  readonly property string vencordThemesDir: configBase + "/Vencord/themes"
  readonly property var vscodeExtensionDirs: [
    homeDir + "/.vscode/extensions/wisp-theme",
    homeDir + "/.vscode-oss/extensions/wisp-theme",
    homeDir + "/.var/app/com.visualstudio.code/data/vscode/extensions/wisp-theme",
    homeDir + "/.var/app/com.vscodium.codium/data/vscode-oss/extensions/wisp-theme"
  ]
  readonly property var vscodeSettingsFiles: [
    configBase + "/Code/User/settings.json",
    configBase + "/Code - OSS/User/settings.json",
    homeDir + "/.var/app/com.visualstudio.code/config/Code/User/settings.json",
    homeDir + "/.var/app/com.vscodium.codium/config/VSCodium/User/settings.json"
  ]
  readonly property var firefoxProfileRoots: [
    configBase + "/mozilla/firefox",
    homeDir + "/.mozilla/firefox",
    homeDir + "/.var/app/org.mozilla.firefox/.mozilla/firefox",
    homeDir + "/.var/app/org.mozilla.firefox/config/mozilla/firefox",
    homeDir + "/snap/firefox/common/.mozilla/firefox"
  ]

  readonly property string settingsFile: cacheDir + "/settings.json"
  readonly property string colorsFile: cacheDir + "/colors.json"
  readonly property string notificationHistoryFile: cacheDir + "/notification-history.json"
  readonly property string clipboardHistoryFile: cacheDir + "/clipboard-history.json"
  readonly property string networkUsageFile: cacheDir + "/network-usage.json"
  readonly property string niriConfigFile: niriDir + "/config.kdl"
  readonly property string wispNiriFile: niriDir + "/wisp-shell.kdl"
  readonly property string ghosttyConfigFile: ghosttyDir + "/config"
  readonly property string ghosttyThemeFile: ghosttyDir + "/themes/wisp"

  property bool ready: false

  function expand(path) {
    if (typeof path !== "string")
      return "";
    let clean = path.trim().replace(/^file:\/\//, "");
    if (clean.startsWith("~/") && homeDir.length > 0) {
      clean = homeDir + clean.slice(1);
    }
    return clean;
  }

  function toFileUrl(path) {
    const clean = expand(path);
    return clean ? ("file://" + clean) : "";
  }

  function hasValidFileViewPath(view) {
    return Boolean(root.ready && view && view.path && view.path.toString().length > 0);
  }

  Component.onCompleted: mkdirProc.running = true

  Process {
    id: mkdirProc
    command: ["mkdir", "-p", root.cacheDir]
    onRunningChanged: {
      if (!running) {
        root.ready = true;
      }
    }
  }
}
