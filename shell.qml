import Quickshell
import qs.modules.wallpaper
import qs.services
import qs.configs

ShellRoot {
  Wallpaper {}

  readonly property var _settingsService: SettingsService
  readonly property var _niriConfig: NiriConfig
}
