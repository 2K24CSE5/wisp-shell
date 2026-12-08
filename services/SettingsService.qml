pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
  id: root

  IpcHandler {
    target: "settings"

    function setWallpaper(path: string): void {
      WallpaperService.setWallpaper(path);
    }
  }
}
