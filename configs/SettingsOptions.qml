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
      id: "display",
      title: "Display",
      icon: "monitor",
      source: Qt.resolvedUrl("../modules/settings/DisplayTab.qml")
    },
    {
      id: "network",
      title: "Network",
      icon: "wifi",
      source: Qt.resolvedUrl("../modules/settings/NetworkTab.qml")
    },
    {
      id: "bluetooth",
      title: "Bluetooth",
      icon: "bluetooth",
      source: Qt.resolvedUrl("../modules/settings/BluetoothTab.qml")
    },
    {
      id: "audio",
      title: "Audio",
      icon: "volume_up",
      source: Qt.resolvedUrl("../modules/settings/AudioTab.qml")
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
      id: "power",
      title: "Power",
      icon: "bolt",
      source: Qt.resolvedUrl("../modules/settings/PowerTab.qml")
    },
    {
      id: "system",
      title: "System",
      icon: "tune",
      source: Qt.resolvedUrl("../modules/settings/SystemTab.qml")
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
    { tabIndex: 0, icon: "text_fields", title: "Text Font", subtitle: "Choose the shell interface font", keywords: "font typography typeface text family", match: "Text Font", available: true },
    { tabIndex: 0, icon: "format_size", title: "Text Size", subtitle: "Adjust interface text size", keywords: "font size text scale compact large typography", match: "Text Size", available: true },
    { tabIndex: 0, icon: "arrow_selector_tool", title: "Cursor", subtitle: "Minimal rounded cursor matching your theme", keywords: "cursor pointer mouse theme custom size", match: "Cursor", available: true },
    { tabIndex: 0, icon: "rounded_corner", title: "Corner Radius", subtitle: "Choose a roundness for the shell", keywords: "roundness corners shell", match: "Corner Radius", available: true },
    { tabIndex: 0, icon: "animation", title: "Animation Speed", subtitle: "Adjust motion speed or turn animations off", keywords: "animations motion speed reduce off fast slow", match: "Animation Speed", available: true },
    { tabIndex: 0, icon: "tune", title: "Motion Style", subtitle: "Choose how animations ease and settle", keywords: "animations motion curve easing crisp expressive bouncy", match: "Motion Style", available: true },
    { tabIndex: 0, icon: "format_paint", title: "App Theming", subtitle: "Apply shell colors to all supported apps", keywords: "app theming master toggle enable disable templates", match: "App Theming", available: true },
    { tabIndex: 0, icon: "public", title: "Firefox", subtitle: "Apply shell colors to Firefox browser", keywords: "app theming template firefox browser userchrome colors", match: "Firefox", available: ThemeService.firefoxAvailable },
    { tabIndex: 0, icon: "terminal", title: "Ghostty", subtitle: "Apply shell colors to Ghostty terminal", keywords: "app theming template terminal ghostty colors", match: "Ghostty", available: ThemeService.ghosttyAvailable },
    { tabIndex: 0, icon: "palette", title: "GTK", subtitle: "Apply shell colors to GTK 3 & GTK 4 apps", keywords: "app theming template gtk libadwaita colors", match: "GTK", available: ThemeService.gtkAvailable },
    { tabIndex: 0, icon: "edit_note", title: "Neovim", subtitle: "Apply shell colors to Neovim (works with any setup)", keywords: "app theming template neovim nvim editor colors", match: "Neovim", available: ThemeService.neovimAvailable },
    { tabIndex: 0, icon: "widgets", title: "Qt", subtitle: "Apply shell colors to Qt 5 & Qt 6 apps", keywords: "app theming template qt qt5ct qt6ct colors", match: "Qt", available: ThemeService.qtAvailable },
    { tabIndex: 0, icon: "code", title: "Starship", subtitle: "Apply shell colors to Starship prompt", keywords: "app theming template starship prompt shell colors", match: "Starship", available: ThemeService.starshipAvailable },
    { tabIndex: 0, icon: "forum", title: "Vesktop", subtitle: "Apply shell colors to Vesktop & Vencord", keywords: "app theming template vesktop vencord discord colors", match: "Vesktop", available: ThemeService.vesktopAvailable },
    { tabIndex: 0, icon: "integration_instructions", title: "VS Code", subtitle: "Sync Wisp Dark & Light theme extension", keywords: "app theming template vscode code oss codium editor colors", match: "VS Code", available: ThemeService.vscodeAvailable },
    { tabIndex: 1, icon: "brightness_medium", title: "Brightness", subtitle: "Adjust display brightness", keywords: "display screen brightness backlight dim", match: "Brightness", available: BrightnessService.available || BrightnessService.externalDisplays.length > 0 },
    { tabIndex: 1, icon: "lightbulb", title: "Other Lights", subtitle: "Control keyboard backlight and other lights", keywords: "display keyboard backlight leds lights aux", match: "Other Lights", available: BrightnessService.auxLights.length > 0 },
    { tabIndex: 1, icon: "power_settings_new", title: "Enabled", subtitle: "Turn this display output on or off", keywords: "display monitor enable disable off on", match: "Enabled", available: DisplayService.outputs.length > 1 },
    { tabIndex: 1, icon: "open_with", title: "Position", subtitle: "Place this display relative to the other monitor", keywords: "display monitor position arrange layout left right above below multi", match: "Position", available: DisplayService.outputs.length > 1 },
    { tabIndex: 1, icon: "nightlight", title: "Night Light", subtitle: "Reduce blue light for comfortable viewing", keywords: "display screen warm blue light wlsunset", match: "Night Light", available: BrightnessService.nightLightAvailable },
    { tabIndex: 1, icon: "thermostat", title: "Color Temperature", subtitle: "Adjust night light warmth", keywords: "display night light kelvin warm", match: "Color Temperature", available: BrightnessService.nightLightAvailable },
    { tabIndex: 1, icon: "schedule", title: "Custom Schedule", subtitle: "Automatically turn night light on and off at set times", keywords: "display night light schedule time sunset sunrise", match: "Custom Schedule", available: BrightnessService.nightLightAvailable },
    { tabIndex: 1, icon: "screen_rotation", title: "Rotation", subtitle: "Orient the display output", keywords: "display monitor rotate orientation transform", match: "Rotation", available: true },
    { tabIndex: 1, icon: "display_settings", title: "Resolution", subtitle: "Choose resolution and refresh rate", keywords: "display monitor resolution hz refresh mode", match: "Resolution", available: true },
    { tabIndex: 1, icon: "sync", title: "Variable Refresh Rate", subtitle: "Reduce screen tearing on supported displays", keywords: "display monitor vrr adaptive sync freesync", match: "Variable Refresh Rate", available: true },
    { tabIndex: 2, icon: "wifi", title: "Wi-Fi", subtitle: "Enable or disable the wireless adapter", keywords: "network wifi wireless adapter internet", match: "Wi-Fi", available: NetworkService.wifiDevice !== null },
    { tabIndex: 2, icon: "wifi", title: "Available Networks", subtitle: "Connect to or forget wireless networks", keywords: "network wifi ssid password connect forget scan", match: "Available Networks", available: NetworkService.wifiDevice !== null },
    { tabIndex: 2, icon: "wifi_find", title: "Hidden Network", subtitle: "Connect to a network that doesn't broadcast its name", keywords: "network wifi hidden ssid connect", match: "Hidden Network", available: NetworkService.wifiDevice !== null },
    { tabIndex: 2, icon: "history", title: "Saved Networks", subtitle: "Manage saved Wi-Fi profiles", keywords: "network wifi saved profiles forget manage", match: "Saved Networks", available: NetworkService.wifiDevice !== null },
    { tabIndex: 2, icon: "vpn_key", title: "VPN", subtitle: "Manage OpenVPN and WireGuard connections", keywords: "network vpn wireguard openvpn tunnel", match: "VPN", available: true },
    { tabIndex: 2, icon: "data_usage", title: "Data Usage", subtitle: "Session downloaded and uploaded totals", keywords: "network data usage traffic bandwidth rx tx download upload stats", match: "Data Usage", available: true },
    { tabIndex: 2, icon: "settings_ethernet", title: "Ethernet", subtitle: "View wired network connection status", keywords: "network ethernet wired lan connection", match: "Ethernet", available: NetworkService.wiredDevice !== null },
    { tabIndex: 3, icon: "bluetooth", title: "Bluetooth", subtitle: "Enable or disable the Bluetooth adapter", keywords: "bluetooth wireless adapter power toggle", match: "Bluetooth", available: BluetoothService.available },
    { tabIndex: 3, icon: "visibility", title: "Discoverable", subtitle: "Allow other devices to find this computer", keywords: "bluetooth discoverable visible pairing broadcast", match: "Discoverable", available: BluetoothService.available },
    { tabIndex: 3, icon: "filter_list", title: "Hide Unnamed Devices", subtitle: "Filter out raw Bluetooth addresses while scanning", keywords: "bluetooth hide unnamed filter mac ble scan", match: "Hide Unnamed Devices", available: BluetoothService.available },
    { tabIndex: 3, icon: "badge", title: "Device Name", subtitle: "Name visible to other Bluetooth devices", keywords: "bluetooth alias hostname rename adapter name", match: "Device Name", available: BluetoothService.available },
    { tabIndex: 3, icon: "bluetooth_connected", title: "Paired Devices", subtitle: "Connect, disconnect, or forget paired Bluetooth devices", keywords: "bluetooth paired devices connect disconnect forget", match: "Paired Devices", available: BluetoothService.available },
    { tabIndex: 3, icon: "devices", title: "Available Devices", subtitle: "Scan and pair with nearby Bluetooth devices", keywords: "bluetooth available devices pair connect scan", match: "Available Devices", available: BluetoothService.available },
    { tabIndex: 4, icon: "volume_up", title: "Output", subtitle: "Adjust output volume and choose default speaker or headset", keywords: "audio sound output volume speaker headphones mute test", match: "Output", available: true },
    { tabIndex: 4, icon: "trending_up", title: "Volume Boost", subtitle: "Allow output volume up to 150%", keywords: "audio sound volume boost overdrive 150 amp loud", match: "Volume Boost", available: true },
    { tabIndex: 4, icon: "mic", title: "Input", subtitle: "Adjust microphone volume and choose default input device", keywords: "audio sound input microphone mic volume mute", match: "Input", available: true },
    { tabIndex: 4, icon: "tune", title: "Applications", subtitle: "Adjust per-application volume levels", keywords: "audio sound mixer apps applications volume", match: "Applications", available: AudioService.appStreams.length > 0 },
    { tabIndex: 5, icon: "open_in_full", title: "Window Maximized", subtitle: "Open new windows maximized by default", keywords: "niri window tile maximize", match: "Window Maximized", available: true },
    { tabIndex: 5, icon: "space_bar", title: "Gaps", subtitle: "Adjust the spacing around windows", keywords: "niri margin padding gap", match: "Gaps", available: true },
    { tabIndex: 5, icon: "rounded_corner", title: "Corner Radius", subtitle: "Adjust the corner radius of windows", keywords: "niri window roundness corners", match: "Corner Radius", available: true },
    { tabIndex: 5, icon: "crop_square", title: "Focus Ring", subtitle: "Highlight the active window", keywords: "niri border highlight", match: "Focus Ring", available: true },
    { tabIndex: 5, icon: "line_weight", title: "Focus Ring Width", subtitle: "Adjust the thickness of the focus ring", keywords: "niri border thickness", match: "Focus Ring Width", available: Config.focusRingEnabled },
    { tabIndex: 5, icon: "keyboard", title: "Configure Keybinds", subtitle: "Customize keyboard shortcuts", keywords: "niri shortcuts hotkeys bindings", match: "Configure Keybinds", available: true },
    { tabIndex: 6, icon: "grid_view", title: "View Mode", subtitle: "Display apps as a grid or list", keywords: "launcher layout grid list", match: "View Mode", available: true },
    { tabIndex: 6, icon: "view_column", title: "Grid Columns", subtitle: "Number of apps per row in grid mode", keywords: "launcher columns apps", match: "Grid Columns", available: Config.launcherLayout === "grid" },
    { tabIndex: 6, icon: "history", title: "Sort by Recent", subtitle: "Float frequently launched apps to the top", keywords: "launcher usage history", match: "Sort by Recent", available: true },
    { tabIndex: 6, icon: "delete_sweep", title: "Clear Launch History", subtitle: "Clear all tracked launcher apps", keywords: "launcher history reset", match: "Clear Launch History", available: true },
    { tabIndex: 7, icon: "notifications_off", title: "Do Not Disturb", subtitle: "Silence incoming notification toasts", keywords: "dnd mute quiet", match: "Do Not Disturb", available: true },
    { tabIndex: 7, icon: "volume_up", title: "Notification Sound", subtitle: "Play a chime on incoming notifications", keywords: "audio alert chime", match: "Notification Sound", available: true },
    { tabIndex: 7, icon: "history", title: "Save History", subtitle: "Keep dismissed notifications on disk", keywords: "notification log history", match: "Save History", available: true },
    { tabIndex: 7, icon: "format_list_numbered", title: "History Limit", subtitle: "Maximum dismissed notifications to keep", keywords: "notification history max", match: "History Limit", available: Config.saveNotificationHistory },
    { tabIndex: 7, icon: "delete_sweep", title: "Clear History", subtitle: "Clear saved notification history", keywords: "notification delete reset", match: "Clear History", available: true },
    { tabIndex: 8, icon: "battery_full", title: "Battery Settings", subtitle: "Charge limit, auto saver, alerts, and health", keywords: "battery health capacity cycles temperature details alerts charge limit auto power saver", match: "Battery Settings", available: BatteryService.available },
    { tabIndex: 8, icon: "schedule", title: "Idle & Lock", subtitle: "Timers, dim before lock, lid action, and battery overrides", keywords: "idle lock suspend fade timer screen dim lid close battery", match: "Idle & Lock", available: true },
    { tabIndex: 8, icon: "bolt", title: "Power Profile", subtitle: "Power Saver, Balanced, or Performance", keywords: "battery cpu mode performance saver balanced", match: "Power Profile", available: true },
    { tabIndex: 8, icon: "notifications_active", title: "Low Battery Notification", subtitle: "Notify when battery drops below threshold", keywords: "battery alert warning", match: "Low Battery Notification", available: BatteryService.available },
    { tabIndex: 8, icon: "battery_alert", title: "Low Battery Threshold", subtitle: "Percentage where battery shows as low", keywords: "battery percent", match: "Low Battery Threshold", available: BatteryService.available },
    { tabIndex: 8, icon: "battery_3_bar", title: "Warning Threshold", subtitle: "Percentage where battery shows as warning", keywords: "battery percent warning", match: "Warning Threshold", available: BatteryService.available },
    { tabIndex: 8, icon: "timer", title: "Auto Lock Timer", subtitle: "Lock the screen after a period of inactivity", keywords: "idle timeout screen", match: "Auto Lock Timer", available: true },
    { tabIndex: 8, icon: "timelapse", title: "Lock Fade Period", subtitle: "Fade to black before locking the screen", keywords: "idle dim animation", match: "Lock Fade Period", available: Config.idleAutoLockMinutes > 0 },
    { tabIndex: 8, icon: "bedtime", title: "Auto Suspend", subtitle: "Suspend the system after a period of inactivity", keywords: "idle sleep", match: "Auto Suspend", available: true },
    { tabIndex: 8, icon: "lock_person", title: "Lock on Suspend", subtitle: "Lock the screen before suspending or closing the lid", keywords: "lid sleep hibernate", match: "Lock on Suspend", available: true },
    { tabIndex: 9, icon: "schedule", title: "Clock Format", subtitle: "Display time in 12-hour or 24-hour format", keywords: "system calendar clock time am pm 24 date", match: "Clock Format", available: true },
    { tabIndex: 9, icon: "timer", title: "Show Seconds", subtitle: "Display seconds next to the clock in Calendar", keywords: "system calendar clock seconds time", match: "Show Seconds", available: true },
    { tabIndex: 9, icon: "calendar_view_week", title: "Week Starts On", subtitle: "Choose the first day of the week in Calendar", keywords: "system calendar monday sunday first day week", match: "Week Starts On", available: true },
    { tabIndex: 9, icon: "format_list_numbered", title: "Show Week Numbers", subtitle: "Show ISO week numbers alongside the month grid", keywords: "system calendar iso week numbers", match: "Show Week Numbers", available: true },
    { tabIndex: 9, icon: "apps", title: "Default Apps", subtitle: "Browser, file manager, text editor, and terminal", keywords: "system default apps browser file manager editor terminal xdg mime", match: "Default Apps", available: true },
    { tabIndex: 9, icon: "rocket_launch", title: "Startup Apps", subtitle: "Commands launched automatically with Niri", keywords: "system startup autostart spawn launch niri login", match: "Startup Apps", available: true },
    { tabIndex: 9, icon: "content_paste", title: "Clipboard", subtitle: "History limit, toggle, and clear saved clips", keywords: "system clipboard history copy paste limit clear", match: "Clipboard", available: true },
    { tabIndex: 9, icon: "build", title: "Shell & Compositor", subtitle: "Reload Niri config, restart Wisp, and reset settings", keywords: "system shell compositor niri reload restart reset defaults settings maintenance", match: "Shell & Compositor", available: true },
    { tabIndex: 9, icon: "info", title: "About", subtitle: "System, hardware, and version details", keywords: "about os kernel hostname uptime cpu ram memory gpu niri quickshell version", match: "About", available: true }
  ]
}
