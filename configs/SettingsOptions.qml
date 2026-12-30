pragma Singleton
import Quickshell
import QtQuick
import qs.configs
import qs.services

Singleton {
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
      icon: "local_fire_department",
      source: Qt.resolvedUrl("../modules/settings/NiriTab.qml")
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
      id: "calendar",
      title: "Calendar",
      icon: "calendar_today",
      source: Qt.resolvedUrl("../modules/settings/CalendarTab.qml")
    },
    {
      id: "power",
      title: "Power",
      icon: "bolt",
      source: Qt.resolvedUrl("../modules/settings/PowerTab.qml")
    }
  ]

  readonly property var keybindModifierNames: ["Mod", "Ctrl", "Alt", "Shift"]

  readonly property var paletteSourceOptions: [
    {
      value: "matugen",
      label: "Dynamic"
    },
    {
      value: "builtin",
      label: "Preset"
    },
    {
      value: "custom",
      label: "Custom"
    }
  ]

  readonly property var launcherLayoutOptions: [
    {
      value: "grid",
      label: "Grid",
      icon: "grid_view"
    },
    {
      value: "list",
      label: "List",
      icon: "view_list"
    }
  ]

  readonly property var idleAutoLockOptions: [
    { value: 0, label: "Off" },
    { value: 1, label: "1m" },
    { value: 2, label: "2m" },
    { value: 5, label: "5m" },
    { value: 10, label: "10m" },
    { value: 15, label: "15m" },
    { value: 20, label: "20m" },
    { value: 30, label: "30m" },
    { value: 45, label: "45m" },
    { value: 60, label: "1hr" },
    { value: 120, label: "2hr" },
    { value: 180, label: "3hr" }
  ]

  readonly property var idleFadePeriodOptions: [
    { value: 0, label: "Off" },
    { value: 1, label: "1s" },
    { value: 2, label: "2s" },
    { value: 3, label: "3s" },
    { value: 5, label: "5s" },
    { value: 8, label: "8s" },
    { value: 10, label: "10s" },
    { value: 15, label: "15s" },
    { value: 20, label: "20s" },
    { value: 30, label: "30s" }
  ]

  readonly property var idleAutoSuspendOptions: [
    { value: 0, label: "Off" },
    { value: 5, label: "5m" },
    { value: 10, label: "10m" },
    { value: 15, label: "15m" },
    { value: 20, label: "20m" },
    { value: 30, label: "30m" },
    { value: 45, label: "45m" },
    { value: 60, label: "1hr" },
    { value: 120, label: "2hr" },
    { value: 180, label: "3hr" }
  ]

  readonly property var searchIndex: [
    { tabIndex: 0, icon: "wallpaper", title: "Wallpaper", subtitle: "Choose a wallpaper", keywords: "background image picture", match: "Wallpaper", available: true },
    { tabIndex: 0, icon: "palette", title: "Palette Source", subtitle: "Choose where colors come from", keywords: "theme accent scheme matugen dynamic preset custom colors", match: "Palette Source", available: true },
    { tabIndex: 0, icon: "dark_mode", title: "Palette Mode", subtitle: "Switch between dark and light palette", keywords: "dark light appearance theme mode", match: "Palette Mode", available: true },
    { tabIndex: 0, icon: "rounded_corner", title: "Corner Radius", subtitle: "Choose a roundness for the shell", keywords: "roundness corners shell", match: "Corner Radius", available: true },
    { tabIndex: 0, icon: "format_paint", title: "App Theming", subtitle: "Apply shell colors to all supported apps", keywords: "app theming master toggle enable disable templates", match: "App Theming", available: true },
    { tabIndex: 0, icon: "public", title: "Firefox", subtitle: "Apply shell colors to Firefox browser", keywords: "app theming template firefox browser userchrome colors", match: "Firefox", available: ThemeService.firefoxAvailable },
    { tabIndex: 0, icon: "terminal", title: "Ghostty", subtitle: "Apply shell colors to Ghostty terminal", keywords: "app theming template terminal ghostty colors", match: "Ghostty", available: ThemeService.ghosttyAvailable },
    { tabIndex: 0, icon: "palette", title: "GTK", subtitle: "Apply shell colors to GTK 3 & GTK 4 apps", keywords: "app theming template gtk libadwaita colors", match: "GTK", available: ThemeService.gtkAvailable },
    { tabIndex: 0, icon: "edit_note", title: "Neovim", subtitle: "Apply shell colors to Neovim (works with any setup)", keywords: "app theming template neovim nvim editor colors", match: "Neovim", available: ThemeService.neovimAvailable },
    { tabIndex: 0, icon: "widgets", title: "Qt", subtitle: "Apply shell colors to Qt 5 & Qt 6 apps", keywords: "app theming template qt qt5ct qt6ct colors", match: "Qt", available: ThemeService.qtAvailable },
    { tabIndex: 0, icon: "code", title: "Starship", subtitle: "Apply shell colors to Starship prompt", keywords: "app theming template starship prompt shell colors", match: "Starship", available: ThemeService.starshipAvailable },
    { tabIndex: 0, icon: "forum", title: "Vesktop", subtitle: "Apply shell colors to Vesktop & Vencord", keywords: "app theming template vesktop vencord discord colors", match: "Vesktop", available: ThemeService.vesktopAvailable },
    { tabIndex: 0, icon: "integration_instructions", title: "VS Code", subtitle: "Sync Wisp Dark & Light theme extension", keywords: "app theming template vscode code oss codium editor colors", match: "VS Code", available: ThemeService.vscodeAvailable },
    { tabIndex: 1, icon: "open_in_full", title: "Window Maximized", subtitle: "Open new windows maximized by default", keywords: "niri window tile maximize", match: "Window Maximized", available: true },
    { tabIndex: 1, icon: "space_bar", title: "Gaps", subtitle: "Adjust the spacing around windows", keywords: "niri margin padding gap", match: "Gaps", available: true },
    { tabIndex: 1, icon: "rounded_corner", title: "Corner Radius", subtitle: "Adjust the corner radius of windows", keywords: "niri window roundness corners", match: "Corner Radius", available: true },
    { tabIndex: 1, icon: "crop_square", title: "Focus Ring", subtitle: "Highlight the active window", keywords: "niri border highlight", match: "Focus Ring", available: true },
    { tabIndex: 1, icon: "line_weight", title: "Focus Ring Width", subtitle: "Adjust the thickness of the focus ring", keywords: "niri border thickness", match: "Focus Ring Width", available: Config.focusRingEnabled },
    { tabIndex: 1, icon: "keyboard", title: "Configure Keybinds", subtitle: "Customize keyboard shortcuts", keywords: "niri shortcuts hotkeys bindings", match: "Configure Keybinds", available: true },
    { tabIndex: 2, icon: "grid_view", title: "View Mode", subtitle: "Display apps as a grid or list", keywords: "launcher layout grid list", match: "View Mode", available: true },
    { tabIndex: 2, icon: "view_column", title: "Grid Columns", subtitle: "Number of apps per row in grid mode", keywords: "launcher columns apps", match: "Grid Columns", available: Config.launcherLayout === "grid" },
    { tabIndex: 2, icon: "history", title: "Sort by Recent", subtitle: "Float frequently launched apps to the top", keywords: "launcher usage history", match: "Sort by Recent", available: true },
    { tabIndex: 2, icon: "delete_sweep", title: "Clear Launch History", subtitle: "Clear all tracked launcher apps", keywords: "launcher history reset", match: "Clear Launch History", available: true },
    { tabIndex: 3, icon: "notifications_off", title: "Do Not Disturb", subtitle: "Silence incoming notification toasts", keywords: "dnd mute quiet", match: "Do Not Disturb", available: true },
    { tabIndex: 3, icon: "volume_up", title: "Notification Sound", subtitle: "Play a chime on incoming notifications", keywords: "audio alert chime", match: "Notification Sound", available: true },
    { tabIndex: 3, icon: "history", title: "Save History", subtitle: "Keep dismissed notifications on disk", keywords: "notification log history", match: "Save History", available: true },
    { tabIndex: 3, icon: "format_list_numbered", title: "History Limit", subtitle: "Maximum dismissed notifications to keep", keywords: "notification history max", match: "History Limit", available: Config.saveNotificationHistory },
    { tabIndex: 3, icon: "delete_sweep", title: "Clear History", subtitle: "Clear saved notification history", keywords: "notification delete reset", match: "Clear History", available: true },
    { tabIndex: 4, icon: "schedule", title: "Clock Format", subtitle: "Display time in 12-hour or 24-hour format", keywords: "calendar time am pm 24", match: "Clock Format", available: true },
    { tabIndex: 5, icon: "bolt", title: "Power Profile", subtitle: "Power Saver, Balanced, or Performance", keywords: "battery cpu mode performance saver balanced", match: "Power Profile", available: true },
    { tabIndex: 5, icon: "notifications_active", title: "Low Battery Notification", subtitle: "Notify when battery drops below threshold", keywords: "battery alert warning", match: "Low Battery Notification", available: BatteryService.available },
    { tabIndex: 5, icon: "battery_alert", title: "Low Battery Threshold", subtitle: "Percentage where battery shows as low", keywords: "battery percent", match: "Low Battery Threshold", available: BatteryService.available },
    { tabIndex: 5, icon: "battery_3_bar", title: "Warning Threshold", subtitle: "Percentage where battery shows as warning", keywords: "battery percent warning", match: "Warning Threshold", available: BatteryService.available },
    { tabIndex: 5, icon: "timer", title: "Auto Lock Timer", subtitle: "Lock the screen after a period of inactivity", keywords: "idle timeout screen", match: "Auto Lock Timer", available: true },
    { tabIndex: 5, icon: "timelapse", title: "Lock Fade Period", subtitle: "Fade to black before locking the screen", keywords: "idle dim animation", match: "Lock Fade Period", available: Config.idleAutoLockMinutes > 0 },
    { tabIndex: 5, icon: "bedtime", title: "Auto Suspend", subtitle: "Suspend the system after a period of inactivity", keywords: "idle sleep", match: "Auto Suspend", available: true },
    { tabIndex: 5, icon: "lock_person", title: "Lock on Suspend", subtitle: "Lock the screen before suspending or closing the lid", keywords: "lid sleep hibernate", match: "Lock on Suspend", available: true }
  ]
}
