pragma Singleton
import Quickshell
import QtQuick
import qs.configs
import qs.services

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

  function overviewInset(width, height, kind, controlSize, percent) {
    const pct = (typeof percent === "number" && percent > 0) ? percent : 6.0;
    const inset = (kind === "target" || NiriService.overviewOpen) ? percentValue(minScreenEdge(width, height), pct) : 0;
    if (inset <= 0 || kind === "inset" || kind === "target")
      return inset;
    if (kind === "corner")
      return Math.max(8, Math.round(inset * 0.35));
    if (kind === "margin")
      return Math.max(0, Math.round((inset - (Number(controlSize) || 0)) / 2));
    return inset;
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

  function space(width, height, role, scale) {
    const specs = {
      layout: {
        pct: 1.5,
        min: 16
      },
      section: {
        pct: 0.65,
        min: 8
      },
      gutter: {
        pct: 0.18,
        min: 2
      }
    };
    const entry = specs[role] || specs.section;
    if (width <= 0 || height <= 0)
      return entry.min;

    return Math.max(entry.min, percentValue(minScreenEdge(width, height), entry.pct * scaleFactor(scale, 1.0)));
  }

  function size(width, height, name, scale) {
    const portrait = isPortrait(width, height);
    const spec = {
      micro: {
        pct: 0.70,
        min: 6
      },
      nano: {
        pct: 0.90,
        min: 8
      },
      labelMini: {
        pct: 1.05,
        min: 9
      },
      labelSmall: {
        pct: 1.15,
        min: 10
      },
      labelMedium: {
        pct: 1.35,
        min: 11
      },
      labelLarge: {
        pct: 1.55,
        min: 12
      },
      labelWide: {
        pct: 1.70,
        min: 13
      },
      bodyCompact: {
        pct: 1.65,
        min: 13
      },
      bodySmall: {
        pct: 1.80,
        min: 14
      },
      bodyMedium: {
        pct: 2.10,
        min: 16
      },
      bodyLarge: {
        pct: 2.40,
        min: 18
      },
      bodyWide: {
        pct: 2.75,
        min: 20
      },
      titleCompact: {
        pct: 2.80,
        min: 20
      },
      titleSmall: {
        pct: 3.00,
        min: 22
      },
      titleMedium: {
        pct: 3.80,
        min: 26
      },
      titleLarge: {
        pct: 4.40,
        min: 32
      },
      titleWide: {
        pct: 4.75,
        min: 34
      },
      headlineCompact: {
        pct: 4.85,
        min: 35
      },
      headlineSmall: {
        pct: 5.00,
        min: 36
      },
      headlineMedium: {
        pct: 5.40,
        min: 40
      },
      headlineLarge: {
        pct: 6.00,
        min: 44
      },
      headlineWide: {
        pct: 6.35,
        min: 45
      },
      displayCompact: {
        pct: 6.40,
        min: 45
      },
      displaySmall: {
        pct: 6.60,
        min: 46
      },
      displayMedium: {
        pct: 7.00,
        min: 48
      },
      displayLarge: {
        pct: portrait ? 7.6 : 7.4,
        min: portrait ? 56 : 52
      },
      displayHero: {
        pct: portrait ? 8.6 : 8.4,
        min: portrait ? 64 : 60
      },
      displayMega: {
        pct: portrait ? 10.2 : 9.8,
        min: portrait ? 76 : 72
      },
      previewHeight: {
        pct: portrait ? 20 : 24,
        min: 140,
        axis: "h"
      }
    };

    const entry = spec[name] || spec.bodyMedium;
    if (width <= 0 || height <= 0)
      return entry.min;

    if (entry.axis === "h") {
      const floor = Math.min(height, entry.min);
      return Math.max(floor, percentValue(height, entry.pct));
    }

    const baseDim = portrait ? minScreenEdge(width, height) : height;
    const raw = percentValue(baseDim, entry.pct) * scaleFactor(scale, 1.0);
    return Math.max(entry.min, Math.round(raw));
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

  function settingsWidth(width, height) {
    const percent = isPortrait(width, height) ? 80 : 52;
    const floor = Math.min(width > 0 ? width : 380, 380);
    return Math.max(floor, percentValue(width, percent));
  }

  function settingsHeight(width, height) {
    const percent = isPortrait(width, height) ? 65 : 82;
    const floor = Math.min(height > 0 ? height : 420, 420);
    return Math.max(floor, percentValue(height, percent));
  }

  function notificationWidth(width, height) {
    const percent = isPortrait(width, height) ? 56 : 32;
    const floor = Math.min(width > 0 ? width : 360, 360);
    return Math.max(floor, percentValue(width, percent));
  }

  function notificationHeight(width, height) {
    const percent = isPortrait(width, height) ? 49 : 66;
    const floor = Math.min(height > 0 ? height : 400, 400);
    return Math.max(floor, percentValue(height, percent));
  }

  function wallpaperPreviewHeight(width, height) {
    const percent = isPortrait(width, height) ? 20 : 24;
    const floor = Math.min(height > 0 ? height : 140, 140);
    return Math.max(floor, percentValue(height, percent));
  }

  function toggleWidth(width, height, textWidth, scale) {
    const labelW = Math.max(0, Number(textWidth) || 0);
    const pad = space(width, height, "section", scale) + space(width, height, "gutter", scale) * 3;
    const slotWidth = labelW + pad * 2;
    return Math.round(slotWidth * 2 * scaleFactor(scale, 1.0));
  }

  function stepperValueWidth(width, height, actionSize, textWidth, scale) {
    const minBox = (Number(actionSize) || 0) * 1.4;
    const labelW = Math.max(0, Number(textWidth) || 0);
    const pad = space(width, height, "section", scale) * 2;
    return Math.max(minBox, Math.round((labelW + pad) * scaleFactor(scale, 1.0)));
  }
}
