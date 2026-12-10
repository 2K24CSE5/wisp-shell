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

  function isPortrait(width, height, maxRatio) {
    if (width <= 0 || height <= 0)
      return false;
    const ratio = (maxRatio > 0) ? maxRatio : 0.85;
    return (width / height) < ratio;
  }

  function scaleFactor(scale, fallback) {
    return (scale > 0) ? scale : fallback;
  }

  function resolveSize(width, height, role, scale, specs, fallbackRole, useEdgeForPortrait) {
    if (width <= 0 || height <= 0)
      return specs[fallbackRole].min;

    const entry = specs[role] || specs[fallbackRole];
    const baseDim = (useEdgeForPortrait && isPortrait(width, height)) ? minScreenEdge(width, height) : height;
    const raw = percentValue(baseDim, entry.pct) * scaleFactor(scale, 1.0);
    return Math.max(entry.min, Math.round(raw));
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

    return Math.max(16, percentValue(minScreenEdge(width, height), 1.5 * scaleFactor(scale, 1.0)));
  }

  function sectionGap(width, height, scale) {
    if (width <= 0 || height <= 0)
      return 8;

    return Math.max(8, percentValue(minScreenEdge(width, height), 0.65 * scaleFactor(scale, 1.0)));
  }

  function gutterSize(width, height, scale) {
    if (width <= 0 || height <= 0)
      return 2;

    return Math.max(2, percentValue(minScreenEdge(width, height), 0.18 * scaleFactor(scale, 1.0)));
  }

  function innerRadius(baseRadius, scale, minRadius) {
    const floor = (minRadius >= 0) ? minRadius : 0;
    if (baseRadius <= 0)
      return floor;
    return Math.max(floor, Math.round(baseRadius * scaleFactor(scale, 0.25)));
  }

  function fontSize(width, height, role, scale) {
    const specs = {
      display: {
        pct: 4.2,
        min: 28
      },
      headline: {
        pct: 3.2,
        min: 20
      },
      title: {
        pct: 2.5,
        min: 15
      },
      body: {
        pct: 1.95,
        min: 12
      },
      subhead: {
        pct: 1.7,
        min: 11
      },
      label: {
        pct: 1.45,
        min: 10
      },
      badge: {
        pct: 1.35,
        min: 10
      },
      caption: {
        pct: 1.25,
        min: 10
      }
    };
    return resolveSize(width, height, role, scale, specs, "body", isPortrait(width, height));
  }

  function iconSize(width, height, role, scale) {
    const specs = {
      compact: {
        pct: 1.35,
        min: 12
      },
      badge: {
        pct: 1.5,
        min: 12
      },
      inline: {
        pct: 1.65,
        min: 14
      },
      action: {
        pct: 2.05,
        min: 18
      },
      featured: {
        pct: 2.65,
        min: 22
      },
      hero: {
        pct: 3.35,
        min: 24
      },
      display: {
        pct: 4.4,
        min: 32
      }
    };
    return resolveSize(width, height, role, scale, specs, "inline", isPortrait(width, height));
  }

  function iconWellSize(containerHeight, scale) {
    const base = Math.round(containerHeight * 0.68 * scaleFactor(scale, 1.0));
    return Math.max(32, base);
  }

  function glyphSizeFor(wellSize, scale) {
    const base = Math.round(wellSize * 0.66 * scaleFactor(scale, 1.0));
    return Math.max(20, base);
  }

  function controlSize(width, height, role, scale) {
    const portrait = isPortrait(width, height);
    const specs = {
      row: {
        pct: portrait ? 8.4 : 7.8,
        min: portrait ? 62 : 54
      },
      bar: {
        pct: portrait ? 7.6 : 7.2,
        min: portrait ? 52 : 48
      },
      action: {
        pct: 3.8,
        min: 28
      },
      pill: {
        pct: 3.6,
        min: 26
      }
    };
    return resolveSize(width, height, role, scale, specs, "bar", portrait);
  }

  function launcherWidth(width, height) {
    const percent = isPortrait(width, height) ? 60 : 36;
    const floor = Math.min(width > 0 ? width : 360, 360);
    return Math.max(floor, percentValue(width, percent));
  }

  function launcherHeight(width, height) {
    const percent = isPortrait(width, height) ? 40 : 60;
    const floor = Math.min(height > 0 ? height : 420, 420);
    return Math.max(floor, percentValue(height, percent));
  }
}
