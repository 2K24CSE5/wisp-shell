pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import qs.configs

Singleton {
  id: root

  readonly property var defaultSettings: ({
      wallpaper: "",
      separateModeWallpapers: false,
      wallpaperDark: "",
      wallpaperLight: "",
      wallpaperFit: "fill",
      iconFont: "Material Symbols Rounded",
      textFont: "Inter",
      textScale: 1.0,
      cursorTheme: "wisp-cursor",
      cursorSize: 28,
      cursorStyle: "minimal",
      paletteMode: "dark",
      paletteSource: "matugen",
      palettePreset: "default",
      paletteScheme: "scheme-tonal-spot",
      paletteSourceColorIndex: 0,
      paletteAccent: "",
      paletteCustom: ({
          dark: {},
          light: {}
        }),
      baseRadius: 12,
      animationSpeed: "default",
      animationStyle: "expressive",
      layoutGap: 12,
      windowRadius: 12,
      openWindowMaximized: true,
      focusRingEnabled: false,
      focusRingWidth: 2,
      blurEnabled: true,
      blurStyle: "frosted",
      blurPasses: 3,
      blurXray: false,
      blurAppsEnabled: false,
      overviewBlur: true,
      displayOverrides: ({}),
      keybinds: ({}),
      launcherUsage: ({}),
      launcherLayout: "grid",
      launcherColumns: 4,
      launcherSortByRecent: true,
      clock24Hour: false,
      dateFormat: "MMM d, yyyy",
      calendarAutoTimezone: false,
      calendarShowSeconds: true,
      calendarWeekStartMonday: false,
      calendarShowWeekNumbers: false,
      calendarShowHolidays: false,
      calendarHolidaySource: "",
      doNotDisturb: false,
      saveNotificationHistory: true,
      notificationHistoryLimit: 50,
      notificationSound: true,
      batteryLowThreshold: 15,
      batteryWarningThreshold: 30,
      lowBatteryNotification: true,
      autoPowerSaverEnabled: false,
      autoPowerSaverThreshold: 20,
      unsupportedAuxLights: ({}),
      nightLightEnabled: false,
      nightLightTemp: 4000,
      nightLightScheduleEnabled: false,
      nightLightStartTime: "20:00",
      nightLightEndTime: "07:00",
      deviceAudioVolumes: ({}),
      volumeBoost: false,
      filePickerGridMode: true,
      idleAutoLockMinutes: 5,
      idleFadeSeconds: 8,
      idleDimBeforeLock: false,
      idleSuspendMinutes: 0,
      idleBatteryAutoLockMinutes: 0,
      idleBatterySuspendMinutes: 0,
      lidCloseAction: "suspend",
      powerButtonAction: "suspend",
      lockOnSuspend: true,
      themeAppsEnabled: false,
      themeFirefox: false,
      themeGhostty: false,
      themeGtk: false,
      themeNeovim: false,
      themeQt: false,
      themeStarship: false,
      themeVesktop: false,
      themeVscode: false,
      defaultTerminal: "",
      startupApps: [],
      networkDataLimitEnabled: false,
      networkDataLimitGb: 10,
      networkDataWarningPercent: 80,
      clipboardHistoryEnabled: true,
      clipboardHistoryLimit: 50
    })

  property string wallpaper: defaultSettings.wallpaper
  property bool separateModeWallpapers: defaultSettings.separateModeWallpapers
  property string wallpaperDark: defaultSettings.wallpaperDark
  property string wallpaperLight: defaultSettings.wallpaperLight
  property string wallpaperFit: defaultSettings.wallpaperFit
  property string iconFont: defaultSettings.iconFont
  property string textFont: defaultSettings.textFont
  property real textScale: defaultSettings.textScale
  property string cursorTheme: defaultSettings.cursorTheme
  property int cursorSize: defaultSettings.cursorSize
  property string cursorStyle: defaultSettings.cursorStyle
  property string paletteMode: defaultSettings.paletteMode
  property string paletteSource: defaultSettings.paletteSource
  property string palettePreset: defaultSettings.palettePreset
  property string paletteScheme: defaultSettings.paletteScheme
  property int paletteSourceColorIndex: defaultSettings.paletteSourceColorIndex
  property string paletteAccent: defaultSettings.paletteAccent
  property var paletteCustom: defaultSettings.paletteCustom
  property int baseRadius: defaultSettings.baseRadius
  property string animationSpeed: defaultSettings.animationSpeed
  property string animationStyle: defaultSettings.animationStyle
  property int layoutGap: defaultSettings.layoutGap
  property int windowRadius: defaultSettings.windowRadius
  property bool openWindowMaximized: defaultSettings.openWindowMaximized
  property bool focusRingEnabled: defaultSettings.focusRingEnabled
  property int focusRingWidth: defaultSettings.focusRingWidth
  property bool blurEnabled: defaultSettings.blurEnabled
  property string blurStyle: defaultSettings.blurStyle
  property int blurPasses: defaultSettings.blurPasses
  property bool blurXray: defaultSettings.blurXray
  property bool blurAppsEnabled: defaultSettings.blurAppsEnabled
  property bool overviewBlur: defaultSettings.overviewBlur
  property var displayOverrides: defaultSettings.displayOverrides
  property var keybinds: defaultSettings.keybinds
  property var launcherUsage: defaultSettings.launcherUsage
  property string launcherLayout: defaultSettings.launcherLayout
  property int launcherColumns: defaultSettings.launcherColumns
  property bool launcherSortByRecent: defaultSettings.launcherSortByRecent
  property bool clock24Hour: defaultSettings.clock24Hour
  property string dateFormat: defaultSettings.dateFormat
  property bool calendarAutoTimezone: defaultSettings.calendarAutoTimezone
  property bool calendarShowSeconds: defaultSettings.calendarShowSeconds
  property bool calendarWeekStartMonday: defaultSettings.calendarWeekStartMonday
  property bool calendarShowWeekNumbers: defaultSettings.calendarShowWeekNumbers
  property bool calendarShowHolidays: defaultSettings.calendarShowHolidays
  property string calendarHolidaySource: defaultSettings.calendarHolidaySource
  property bool doNotDisturb: defaultSettings.doNotDisturb
  property bool saveNotificationHistory: defaultSettings.saveNotificationHistory
  property int notificationHistoryLimit: defaultSettings.notificationHistoryLimit
  property bool notificationSound: defaultSettings.notificationSound
  property int batteryLowThreshold: defaultSettings.batteryLowThreshold
  property int batteryWarningThreshold: defaultSettings.batteryWarningThreshold
  property bool lowBatteryNotification: defaultSettings.lowBatteryNotification
  property bool autoPowerSaverEnabled: defaultSettings.autoPowerSaverEnabled
  property int autoPowerSaverThreshold: defaultSettings.autoPowerSaverThreshold
  property var unsupportedAuxLights: defaultSettings.unsupportedAuxLights
  property bool nightLightEnabled: defaultSettings.nightLightEnabled
  property int nightLightTemp: defaultSettings.nightLightTemp
  property bool nightLightScheduleEnabled: defaultSettings.nightLightScheduleEnabled
  property string nightLightStartTime: defaultSettings.nightLightStartTime
  property string nightLightEndTime: defaultSettings.nightLightEndTime
  property var deviceAudioVolumes: defaultSettings.deviceAudioVolumes
  property bool volumeBoost: defaultSettings.volumeBoost
  property bool filePickerGridMode: defaultSettings.filePickerGridMode
  property int idleAutoLockMinutes: defaultSettings.idleAutoLockMinutes
  property int idleFadeSeconds: defaultSettings.idleFadeSeconds
  property bool idleDimBeforeLock: defaultSettings.idleDimBeforeLock
  property int idleSuspendMinutes: defaultSettings.idleSuspendMinutes
  property int idleBatteryAutoLockMinutes: defaultSettings.idleBatteryAutoLockMinutes
  property int idleBatterySuspendMinutes: defaultSettings.idleBatterySuspendMinutes
  property string lidCloseAction: defaultSettings.lidCloseAction
  property string powerButtonAction: defaultSettings.powerButtonAction
  property bool lockOnSuspend: defaultSettings.lockOnSuspend
  property bool themeAppsEnabled: defaultSettings.themeAppsEnabled
  property bool themeFirefox: defaultSettings.themeFirefox
  property bool themeGhostty: defaultSettings.themeGhostty
  property bool themeGtk: defaultSettings.themeGtk
  property bool themeNeovim: defaultSettings.themeNeovim
  property bool themeQt: defaultSettings.themeQt
  property bool themeStarship: defaultSettings.themeStarship
  property bool themeVesktop: defaultSettings.themeVesktop
  property bool themeVscode: defaultSettings.themeVscode
  property string defaultTerminal: defaultSettings.defaultTerminal
  property var startupApps: defaultSettings.startupApps
  property bool networkDataLimitEnabled: defaultSettings.networkDataLimitEnabled
  property int networkDataLimitGb: defaultSettings.networkDataLimitGb
  property int networkDataWarningPercent: defaultSettings.networkDataWarningPercent
  property bool clipboardHistoryEnabled: defaultSettings.clipboardHistoryEnabled
  property int clipboardHistoryLimit: defaultSettings.clipboardHistoryLimit

  property bool loaded: false
  readonly property string settingsFileUrl: Directory.ready ? Directory.toFileUrl(Directory.settingsFile) : ""

  function writeSettingsContent(content) {
    if (!Directory.hasValidFileViewPath(settingsFile))
      return;
    settingsFile.setText(content);
  }

  function applySettings(nextSettings) {
    if (!nextSettings || typeof nextSettings !== "object")
      return;

    const keys = Object.keys(defaultSettings);
    for (let i = 0; i < keys.length; i++) {
      const key = keys[i];
      if (key in nextSettings && root[key] !== nextSettings[key]) {
        root[key] = nextSettings[key];
      }
    }
  }

  function saveSettings(nextSettings) {
    const current = {};
    const keys = Object.keys(defaultSettings);
    for (let i = 0; i < keys.length; i++) {
      const key = keys[i];
      current[key] = root[key];
    }
    const merged = Object.assign({}, current, (nextSettings && typeof nextSettings === "object") ? nextSettings : {});
    applySettings(merged);
    if (Directory.hasValidFileViewPath(settingsFile)) {
      writeSettingsContent(JSON.stringify(merged, null, 2) + "\n");
    }
  }

  function set(key, value) {
    if (!(key in defaultSettings))
      return;
    const patch = {};
    patch[key] = value;
    saveSettings(patch);
  }

  function toggle(key) {
    if (!(key in defaultSettings))
      return;
    set(key, !root[key]);
  }

  function loadSettingsFromJson() {
    if (!Directory.hasValidFileViewPath(settingsFile))
      return;
    const raw = settingsFile.text().trim();
    if (!raw) {
      saveSettings(defaultSettings);
      root.loaded = true;
      return;
    }

    try {
      applySettings(JSON.parse(raw));
    } catch (e) {
      console.warn("Config: invalid settings.json, using defaults:", e);
      applySettings(defaultSettings);
    }
    root.loaded = true;
  }

  function handleWatchedFileChange() {
    if (!Directory.hasValidFileViewPath(settingsFile))
      return;
    settingsFile.reload();
  }

  Component.onCompleted: {
    if (Directory.hasValidFileViewPath(settingsFile)) {
      settingsFile.reload();
    }
  }

  Connections {
    target: Directory
    function onReadyChanged() {
      if (Directory.hasValidFileViewPath(settingsFile)) {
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
