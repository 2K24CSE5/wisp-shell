import Quickshell
import qs.modules.wallpaper
import qs.modules.launcher
import qs.modules.settings
import qs.configs

ShellRoot {
  Wallpaper {}
  Launcher {}
  Settings {}

  readonly property var _niriConfig: NiriConfig
}
