pragma Singleton
import Quickshell
import QtQuick
import qs.configs

Singleton {
  id: root

  readonly property string iconFont: Config.iconFont
  readonly property string textFont: Config.textFont
  readonly property int baseRadius: Config.baseRadius
  readonly property int surfaceRadius: Math.round(baseRadius * 1.35)
  readonly property int overlayRadius: Math.round(baseRadius * 0.85)

  function percentValue(dimension, percent) {
    if (dimension <= 0 || percent <= 0)
      return 0;
    return Math.round(dimension * (percent / 100.0));
  }

  function minScreenEdge(width, height) {
    return (width > 0 && height > 0) ? Math.min(width, height) : Math.max(width, height, 0);
  }

  function frameMarginFor(width, height) {
    return percentValue(minScreenEdge(width, height), Config.wallpaperFramePercent);
  }

  function overviewFrameMarginFor(width, height) {
    return percentValue(minScreenEdge(width, height), Config.overviewWallpaperFramePercent);
  }

  function wallpaperFrameMarginFor(width, height, overviewOpen) {
    return overviewOpen ? overviewFrameMarginFor(width, height) : frameMarginFor(width, height);
  }

  function wallpaperBleedFor(width, height, enterScale) {
    if (width <= 0 || height <= 0)
      return 0;

    const minEdge = Math.min(width, height);
    const maxEdge = Math.max(width, height);
    const extraScale = enterScale > 1.0 ? (enterScale - 1.0) : 0;
    const scaleBleed = Math.ceil(maxEdge * extraScale);
    const minBleed = percentValue(minEdge, 2.0);
    return Math.max(minBleed, scaleBleed);
  }
}
