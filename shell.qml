import QtQuick
import Quickshell
import qs.modules.wallpaper
import qs.modules.launcher
import qs.modules.clipboard
import qs.modules.settings
import qs.modules.widgets
import qs.modules.notification
import qs.modules.quicksettings
import qs.modules.battery
import qs.modules.calendar
import qs.modules.screenshot
import qs.modules.osd
import qs.modules.media
import qs.modules.privacy
import qs.modules.polkit
import qs.modules.lockscreen
import qs.modules.idle
import qs.configs
import qs.services

ShellRoot {
  Component.onCompleted: {
    Quickshell.watchFiles = false;
    void NiriConfig;
    void ThemeService;
    void NetworkSettingsService;
  }

  Wallpaper {}
  Launcher {}
  Clipboard {}
  Settings {}
  Widgets {}
  Notification {}
  QuickSettings {}
  Battery {}
  Calendar {}
  Screenshot {}
  Osd {}
  Media {}
  Privacy {}
  Polkit {}
  Lockscreen {}
  Idle {}
}
