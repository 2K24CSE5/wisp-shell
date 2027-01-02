pragma Singleton
import Quickshell
import QtQuick
import qs.configs
import qs.services

Singleton {
  id: root

  readonly property int referenceEdge: 864
  readonly property string iconFont: Config.iconFont
  readonly property string textFont: Config.textFont
  readonly property var textScaleOptions: [
    { label: "Compact", value: 0.9 },
    { label: "Default", value: 1.0 },
    { label: "Large", value: 1.12 }
  ]
  readonly property var textScaleRoles: ({
      labelMini: true,
      labelSmall: true,
      labelMedium: true,
      labelLarge: true,
      labelWide: true,
      bodyCompact: true,
      bodySmall: true,
      bodyMedium: true,
      bodyLarge: true,
      bodyWide: true
    })
  readonly property int baseRadius: Config.baseRadius
  readonly property int innerRadius: baseRadius > 0 ? Math.max(1, Math.round(baseRadius / 3)) : 0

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

  function overviewInset(width, height, kind, controlSize, percent) {
    const pct = (typeof percent === "number" && percent > 0) ? percent : 6.5;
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

    return Math.max(entry.min, percentValue(root.referenceEdge, entry.pct * scaleFactor(scale, 1.0)));
  }

  function size(width, height, name, scale) {
    const portrait = isPortrait(width, height);
    const spec = {
      indicator: {
        pct: 0.50,
        min: 2
      },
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
        pct: 2.20,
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
      },
      launcherWidth: {
        pct: 60,
        min: 360
      },
      launcherHeight: {
        pct: portrait ? 80 : 60,
        min: 420
      },
      clipboardWidth: {
        pct: 52,
        min: 360
      },
      clipboardHeight: {
        pct: portrait ? 72 : 60,
        min: 380
      },
      settingsWidth: {
        pct: 96,
        min: 420
      },
      settingsHeight: {
        pct: portrait ? 120 : 85,
        min: 420
      },
      filePickerWidth: {
        pct: 100,
        min: 400
      },
      filePickerHeight: {
        pct: portrait ? 120 : 85,
        min: 420
      },
      filePickerCellSize: {
        pct: 12.2,
        min: 112
      },
      notificationCenterWidth: {
        pct: 56,
        min: 360
      },
      notificationCenterHeight: {
        pct: portrait ? 76 : 66,
        min: 390
      },
      notificationToastWidth: {
        pct: 52,
        min: 320
      },
      quickSettingsWidth: {
        pct: 46,
        min: 310
      },
      quickSettingsHeight: {
        pct: portrait ? 68 : 56,
        min: 340
      },
      batteryWidth: {
        pct: 52,
        min: 420
      },
      calendarWidth: {
        pct: 48,
        min: 340
      },
      osdWidth: {
        pct: 6.5,
        min: 48
      },
      osdHeight: {
        pct: 32,
        min: 220
      },
      mediaWidth: {
        pct: 56,
        min: 340
      },
      mediaWidgetWidth: {
        pct: 36,
        min: 260
      },
      mediaThumbnail: {
        pct: 15,
        min: 120
      },
      privacyWidth: {
        pct: 40,
        min: 300
      },
      polkitWidth: {
        pct: 48,
        min: 360
      },
      lockCardWidth: {
        pct: 48,
        min: 360
      },
      lockInputWidth: {
        pct: 42,
        min: 320
      }
    };

    const entry = spec[name] || spec.bodyMedium;
    if (width <= 0 || height <= 0)
      return entry.min;

    if (entry.axis === "h") {
      const floor = Math.min(height, entry.min);
      return Math.min(height, Math.max(floor, percentValue(root.referenceEdge, entry.pct)));
    }

    const raw = percentValue(root.referenceEdge, entry.pct) * scaleFactor(scale, 1.0);
    const base = Math.max(entry.min, Math.round(raw));
    if (root.textScaleRoles[name]) {
      const userScale = Number(Config.textScale);
      if (Number.isFinite(userScale) && userScale > 0)
        return Math.max(8, Math.round(base * userScale));
    }
    return base;
  }
}
