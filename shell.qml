import Quickshell
import qs.modules.wallpaper
import qs.modules.launcher
import qs.services
import qs.configs

ShellRoot {
  Wallpaper {}
  Launcher {}

  readonly property var _settingsService: SettingsService
  readonly property var _niriConfig: NiriConfig
}
