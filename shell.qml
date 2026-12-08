import Quickshell
import qs.modules.wallpaper
import qs.services

ShellRoot {
  Wallpaper {}

  readonly property var _settingsService: SettingsService
}
