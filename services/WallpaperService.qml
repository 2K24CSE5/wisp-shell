pragma Singleton
import Quickshell
import QtQuick
import qs.configs

Singleton {
  id: root

  readonly property string currentWallpaper: Directory.toFileUrl(Config.wallpaper)

  function setWallpaper(path: string): void {
    const clean = path ? path.trim() : "";
    if (!clean)
      return;

    const expanded = Directory.expand(clean);
    Config.wallpaper = expanded;
  }
}
