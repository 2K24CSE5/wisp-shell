import Quickshell
import qs.modules.wallpaper
import qs.modules.launcher
import qs.modules.settings
import qs.modules.widgets
import qs.modules.notification
import qs.modules.quicksettings
import qs.modules.battery
import qs.configs

ShellRoot {
  Wallpaper {}
  Launcher {}
  Settings {}
  Widgets {}
  Notification {}
  QuickSettings {}
  Battery {}
  
  readonly property var _niriConfig: NiriConfig
}
