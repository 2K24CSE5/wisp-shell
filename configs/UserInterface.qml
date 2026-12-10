pragma Singleton
import Quickshell
import QtQuick
import qs.configs

Singleton {
  id: root

  readonly property string iconFont: Config.iconFont
  readonly property string textFont: Config.textFont
  readonly property int baseRadius: Config.baseRadius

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

  function layoutSpacing(width, height, scale) {
    if (width <= 0 || height <= 0)
      return 16;

    const factor = (scale > 0) ? scale : 1.0;
    return Math.max(16, percentValue(minScreenEdge(width, height), 1.5 * factor));
  }

  function sectionGap(width, height, scale) {
    if (width <= 0 || height <= 0)
      return 8;

    const factor = (scale > 0) ? scale : 1.0;
    return Math.max(8, percentValue(minScreenEdge(width, height), 0.65 * factor));
  }

  function gutterSize(width, height, scale) {
    if (width <= 0 || height <= 0)
      return 2;

    const factor = (scale > 0) ? scale : 1.0;
    return Math.max(2, percentValue(minScreenEdge(width, height), 0.18 * factor));
  }

  function innerRadius(baseRadius, scale, minRadius) {
    const floor = (minRadius >= 0) ? minRadius : 0;
    if (baseRadius <= 0)
      return floor;
    const factor = (scale > 0) ? scale : 0.25;
    return Math.max(floor, Math.round(baseRadius * factor));
  }

  function fontSize(width, height, role, scale) {
    if (width <= 0 || height <= 0)
      return 14;

    const factor = (scale > 0) ? scale : 1.0;
    let percent = 1.95;
    let minPx = 12;

    switch (role) {
    case "display":
      percent = 4.2;
      minPx = 28;
      break;
    case "headline":
      percent = 3.2;
      minPx = 20;
      break;
    case "title":
      percent = 2.5;
      minPx = 15;
      break;
    case "body":
      percent = 1.95;
      minPx = 12;
      break;
    case "subhead":
      percent = 1.7;
      minPx = 11;
      break;
    case "label":
      percent = 1.45;
      minPx = 10;
      break;
    case "badge":
      percent = 1.35;
      minPx = 10;
      break;
    case "caption":
      percent = 1.25;
      minPx = 10;
      break;
    default:
      percent = 1.95;
      minPx = 12;
      break;
    }

    return Math.max(minPx, Math.round(percentValue(height, percent) * factor));
  }

  function iconSize(width, height, role, scale) {
    if (width <= 0 || height <= 0)
      return 18;

    const factor = (scale > 0) ? scale : 1.0;
    let percent = 1.65;
    let minPx = 14;

    switch (role) {
    case "compact":
      percent = 1.35;
      minPx = 12;
      break;
    case "badge":
      percent = 1.5;
      minPx = 12;
      break;
    case "inline":
      percent = 1.65;
      minPx = 14;
      break;
    case "action":
      percent = 2.05;
      minPx = 18;
      break;
    case "featured":
      percent = 2.65;
      minPx = 22;
      break;
    case "hero":
      percent = 3.35;
      minPx = 24;
      break;
    case "display":
      percent = 4.4;
      minPx = 32;
      break;
    default:
      percent = 1.65;
      minPx = 14;
      break;
    }

    return Math.max(minPx, percentValue(minScreenEdge(width, height), percent * factor));
  }

  function iconWellSize(containerHeight, scale) {
    const factor = (scale > 0) ? scale : 1.0;
    const base = Math.round(containerHeight * 0.68 * factor);
    return Math.max(32, base);
  }

  function glyphSizeFor(wellSize, scale) {
    const factor = (scale > 0) ? scale : 1.0;
    const base = Math.round(wellSize * 0.66 * factor);
    return Math.max(20, base);
  }

  function controlSize(width, height, role, scale) {
    if (width <= 0 || height <= 0)
      return 48;

    const factor = (scale > 0) ? scale : 1.0;
    let percent = 7.2;
    let minPx = 48;

    switch (role) {
    case "row":
      percent = 7.8;
      minPx = 54;
      break;
    case "bar":
      percent = 7.2;
      minPx = 48;
      break;
    case "action":
      percent = 3.8;
      minPx = 28;
      break;
    case "pill":
      percent = 3.6;
      minPx = 26;
      break;
    default:
      percent = 7.2;
      minPx = 48;
      break;
    }

    return Math.max(minPx, Math.round(percentValue(height, percent) * factor));
  }

  function launcherWidth(width, height) {
    const base = percentValue(width, 36);
    const floor = Math.min(width > 0 ? width : 360, 360);
    return Math.max(floor, base);
  }

  function launcherHeight(width, height) {
    const base = percentValue(height, 60);
    const floor = Math.min(height > 0 ? height : 420, 420);
    return Math.max(floor, base);
  }
}
