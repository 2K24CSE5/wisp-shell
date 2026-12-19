import Quickshell
import qs.modules.wallpaper
import qs.modules.launcher
import qs.modules.settings
import qs.modules.widgets
import qs.configs

ShellRoot {
  Wallpaper {}
  Launcher {}
  Settings {}
  Widgets {}

  readonly property var _niriConfig: NiriConfig
}
