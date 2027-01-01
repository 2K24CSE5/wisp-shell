import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.configs
import qs.services
import qs.components

Item {
  id: root

  property real winW: 0
  property real winH: 0

  readonly property int layoutSpace: UserInterface.space(winW, winH, "layout")
  readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property int gutterSpace: UserInterface.space(winW, winH, "gutter")

  readonly property int previewHeight: UserInterface.size(root.winW, root.winH, "previewHeight")
  readonly property int rowHeight: UserInterface.size(root.winW, root.winH, "displaySmall")

  readonly property int rowIconSize: UserInterface.size(root.winW, root.winH, "bodyLarge")
  readonly property int rowTitleFontSize: UserInterface.size(root.winW, root.winH, "bodyCompact")
  readonly property int rowSubtitleFontSize: UserInterface.size(root.winW, root.winH, "labelMedium")
  readonly property int emptyStateFontSize: UserInterface.size(root.winW, root.winH, "bodyCompact")

  readonly property string paletteRowIcon: {
    if (Config.paletteSource === "matugen")
      return "tonality";
    if (Config.paletteSource === "custom")
      return "tune";
    return "palette";
  }

  readonly property string paletteRowTitle: {
    if (Config.paletteSource === "matugen")
      return "Tonal Scheme";
    if (Config.paletteSource === "custom")
      return "Custom Colors";
    return "Presets & Accents";
  }

  readonly property string activePaletteSummary: {
    if (Config.paletteSource === "matugen")
      return SettingsService.findOptionLabel(Palettes.matugenSchemeOptions, Config.paletteScheme, "Tonal Spot");
    if (Config.paletteSource === "custom")
      return "Edit theme color tokens";
    return SettingsService.findOptionLabel(Palettes.presetOptions, Config.palettePreset, "Default") + (Config.paletteAccent ? " · Custom accent" : "");
  }

  readonly property string appThemingSummary: {
    if (!Config.themeAppsEnabled)
      return "Disabled";
    const apps = [
      { available: ThemeService.firefoxAvailable, enabled: Config.themeFirefox },
      { available: ThemeService.ghosttyAvailable, enabled: Config.themeGhostty },
      { available: ThemeService.gtkAvailable, enabled: Config.themeGtk },
      { available: ThemeService.neovimAvailable, enabled: Config.themeNeovim },
      { available: ThemeService.qtAvailable, enabled: Config.themeQt },
      { available: ThemeService.starshipAvailable, enabled: Config.themeStarship },
      { available: ThemeService.vesktopAvailable, enabled: Config.themeVesktop },
      { available: ThemeService.vscodeAvailable, enabled: Config.themeVscode }
    ].filter(a => a.available);
    const total = apps.length;
    const enabled = apps.filter(a => a.enabled).length;
    if (total === 0)
      return "No supported apps detected";
    if (enabled === total)
      return "All " + total + " apps enabled";
    if (enabled === 0)
      return "All apps disabled";
    return enabled + " of " + total + " apps enabled";
  }

  readonly property string appBlurSummary: {
    if (!Config.blurEnabled || !Config.blurAppsEnabled)
      return "Disabled";
    if (!ThemeService.ghosttyAvailable)
      return "No supported apps detected";
    return Config.blurGhostty ? ("Ghostty · " + Number(Theme.activeBlur.backdrop).toFixed(2) + " opacity") : "All apps disabled";
  }

  Connections {
    target: SettingsService
    function onTabSubViewsChanged() {
      if (!SettingsService.tabSubView("appearance") && viewStack.showingSubView)
        viewStack.pop();
    }
  }

  ViewStack {
    id: viewStack
    anchors.fill: parent
    winW: root.winW
    winH: root.winH

    Component.onCompleted: {
      const saved = SettingsService.tabSubView("appearance");
      if (saved.length > 0)
        push(saved);
    }

    onActiveSubViewChanged: {
      SettingsService.setTabSubView("appearance", activeSubView ? subViewSource : "");
    }

    ColumnLayout {
      id: layout
      anchors.fill: parent
      spacing: root.layoutSpace

    Flickable {
      id: appearanceFlick
      Layout.fillWidth: true
      Layout.fillHeight: true
      contentWidth: width
      contentHeight: sectionsColumn.implicitHeight
      clip: true

      SmoothScroll {
        view: appearanceFlick
      }

      ColumnLayout {
        id: sectionsColumn
        width: appearanceFlick.width
        spacing: root.layoutSpace

        SettingsSection {
          winW: root.winW
          winH: root.winH
          icon: "wallpaper"
          title: "Wallpaper"

          ClippingRectangle {
            id: previewBox
            Layout.fillWidth: true
            Layout.preferredHeight: root.previewHeight
            radius: UserInterface.baseRadius
            color: Theme.overlayBackdrop

            Image {
              id: wallpaperPreview
              anchors.fill: parent
              source: Config.wallpaper
              sourceSize: Qt.size(Math.max(1, width), Math.max(1, height))
              fillMode: Image.PreserveAspectCrop
              asynchronous: true
              cache: true
              visible: status === Image.Ready
            }

            Text {
              anchors.centerIn: parent
              readonly property bool hasSource: Config.wallpaper.trim().length > 0
              visible: !hasSource || wallpaperPreview.status === Image.Error
              text: wallpaperPreview.status === Image.Error ? "Unable to load image" : "No wallpaper preview"
              font.family: UserInterface.textFont
              font.pixelSize: root.emptyStateFontSize
              color: Theme.text
            }
          }

          Item {
            id: wallpaperActionRow
            Layout.fillWidth: true
            Layout.preferredHeight: root.rowHeight

            InteractiveSurface {
              anchors {
                fill: parent
                leftMargin: -root.sectionSpace
                rightMargin: -root.sectionSpace
              }
              radius: UserInterface.baseRadius
              color: "transparent"
              hoverColor: Theme.subtleTint
              rippleColor: Theme.primary
              pressedScale: 0.99
              onClicked: {
                FilePickerService.open({
                  title: "Choose Wallpaper",
                  nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp", "*.gif", "*.avif"],
                  onSelect: path => SettingsService.setWallpaper(path),
                  onClose: () => SettingsService.closeOverlayView()
                });
                SettingsService.openOverlayView(Qt.resolvedUrl("../filepicker/FilePicker.qml"));
              }

              SettingsRow {
                anchors {
                  fill: parent
                  leftMargin: root.sectionSpace
                  rightMargin: root.sectionSpace
                }
                winW: root.winW
                winH: root.winH
                icon: "wallpaper"
                title: "Wallpaper"
                subtitle: "Choose a wallpaper"

                Text {
                  text: "chevron_right"
                  font.family: UserInterface.iconFont
                  font.pixelSize: root.rowIconSize
                  color: Theme.text
                }
              }
            }
          }

          SettingsRow {
            id: overviewBlurRow
            winW: root.winW
            winH: root.winH
            icon: "blur_on"
            title: "Overview Backdrop"
            subtitle: "Blur wallpaper behind the workspace in overview"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Solid"
              rightText: "Blur"
              checked: Boolean(Config.overviewBlur)
              onToggled: Config.toggle("overviewBlur")
            }
          }
        }

        SettingsSection {
          winW: root.winW
          winH: root.winH
          icon: "style"
          title: "Style"

          SettingsRow {
            id: paletteSourceRow
            winW: root.winW
            winH: root.winH
            icon: "colors"
            title: "Palette Source"
            subtitle: "Choose where colors come from"

            SegmentedControl {
              winW: root.winW
              winH: root.winH
              segmentColor: Theme.overlayBackdrop
              hoverColor: Theme.subtleTint
              options: SettingsService.paletteSourceOptions
              value: Config.paletteSource
              onSelected: nextValue => SettingsService.setPaletteSource(nextValue)
            }
          }

          Item {
            id: paletteDetailRow
            Layout.fillWidth: true
            Layout.preferredHeight: root.rowHeight

            InteractiveSurface {
              anchors {
                fill: parent
                leftMargin: -root.sectionSpace
                rightMargin: -root.sectionSpace
              }
              radius: UserInterface.baseRadius
              color: "transparent"
              hoverColor: Theme.subtleTint
              rippleColor: Theme.primary
              pressedScale: 0.99
              interactive: !viewStack.showingSubView
              onClicked: viewStack.push(Qt.resolvedUrl("PaletteView.qml"))

              SettingsRow {
                id: paletteDetailContent
                anchors {
                  top: parent.top
                  bottom: parent.bottom
                  left: parent.left
                  right: parent.right
                  leftMargin: root.sectionSpace
                  rightMargin: root.sectionSpace
                }
                winW: root.winW
                winH: root.winH
                icon: root.paletteRowIcon
                title: root.paletteRowTitle
                subtitle: root.activePaletteSummary

                transform: Translate {
                  id: paletteDetailShift
                  x: 0
                }

                Text {
                  text: "chevron_right"
                  font.family: UserInterface.iconFont
                  font.pixelSize: root.rowIconSize
                  color: Theme.text
                }
              }

              Connections {
                target: Config
                function onPaletteSourceChanged() {
                  paletteDetailSwapAnim.restart();
                }
              }

              ParallelAnimation {
                id: paletteDetailSwapAnim

                NumberAnimation {
                  target: paletteDetailContent
                  property: "opacity"
                  from: 0.0
                  to: 1.0
                  duration: Motion.durationShort
                  easing.type: Easing.OutCubic
                }

                NumberAnimation {
                  target: paletteDetailShift
                  property: "x"
                  from: Math.max(4, Math.round(root.sectionSpace * 0.6))
                  to: 0
                  duration: Motion.durationShort
                  easing.type: Easing.OutCubic
                }
              }
            }
          }

          SettingsRow {
            id: darkModeRow
            winW: root.winW
            winH: root.winH
            icon: "brightness_medium"
            title: "Palette Mode"
            subtitle: "Switch between dark and light palette"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Light"
              rightText: "Dark"
              checked: Config.paletteMode === "dark"
              onToggled: SettingsService.togglePaletteMode()
            }
          }

          SettingsRow {
            id: cornerRadiusRow
            winW: root.winW
            winH: root.winH
            icon: "rounded_corner"
            title: "Corner Radius"
            subtitle: "Choose a roundness for the shell"

            Selector {
              winW: root.winW
              winH: root.winH
              value: Config.baseRadius
              minValue: 0
              maxValue: 28
              onChanged: nextValue => SettingsService.setBaseRadius(nextValue)
            }
          }

          Item {
            id: appThemingRow
            Layout.fillWidth: true
            Layout.preferredHeight: root.rowHeight

            InteractiveSurface {
              anchors {
                fill: parent
                leftMargin: -root.sectionSpace
                rightMargin: -root.sectionSpace
              }
              radius: UserInterface.baseRadius
              color: "transparent"
              hoverColor: Theme.subtleTint
              rippleColor: Theme.primary
              pressedScale: 0.99
              interactive: !viewStack.showingSubView
              onClicked: viewStack.push(Qt.resolvedUrl("AppThemingView.qml"))

              SettingsRow {
                anchors {
                  fill: parent
                  leftMargin: root.sectionSpace
                  rightMargin: root.sectionSpace
                }
                winW: root.winW
                winH: root.winH
                icon: "format_paint"
                title: "App Theming"
                subtitle: root.appThemingSummary

                Text {
                  text: "chevron_right"
                  font.family: UserInterface.iconFont
                  font.pixelSize: root.rowIconSize
                  color: Theme.text
                }
              }
            }
          }
        }

        SettingsSection {
          winW: root.winW
          winH: root.winH
          icon: "blur_on"
          title: "Blur"

          SettingsRow {
            id: blurRow
            winW: root.winW
            winH: root.winH
            icon: "blur_on"
            title: "Blur"
            subtitle: "Apply native background blur to shell surfaces"

            Toggle {
              winW: root.winW
              winH: root.winH
              checked: Boolean(Config.blurEnabled)
              onToggled: Config.toggle("blurEnabled")
            }
          }

          SettingsRow {
            id: blurStyleRow
            enabled: Boolean(Config.blurEnabled)
            opacity: Boolean(Config.blurEnabled) ? 1.0 : 0.45
            winW: root.winW
            winH: root.winH
            icon: "layers"
            title: "Blur Style"
            subtitle: "Choose a glass preset for blurred surfaces"

            Behavior on opacity {
              EffectAnimation {
                duration: Motion.durationShort
              }
            }

            SegmentedControl {
              winW: root.winW
              winH: root.winH
              value: Config.blurStyle
              options: [
                { label: "Frosted", value: "frosted" },
                { label: "Crystal", value: "crystal" },
                { label: "Soft", value: "soft" },
                { label: "Matte", value: "matte" }
              ]
              onSelected: optionValue => Config.set("blurStyle", optionValue)
            }
          }

          SettingsRow {
            id: blurPassesRow
            enabled: Boolean(Config.blurEnabled)
            opacity: Boolean(Config.blurEnabled) ? 1.0 : 0.45
            winW: root.winW
            winH: root.winH
            icon: "blur_circular"
            title: "Blur Passes"
            subtitle: "Higher values look smoother (uses more GPU)"

            Behavior on opacity {
              EffectAnimation {
                duration: Motion.durationShort
              }
            }

            Selector {
              winW: root.winW
              winH: root.winH
              value: Config.blurPasses
              minValue: 1
              maxValue: 5
              onChanged: nextValue => Config.set("blurPasses", nextValue)
            }
          }

          SettingsRow {
            id: blurXrayRow
            enabled: Boolean(Config.blurEnabled)
            opacity: Boolean(Config.blurEnabled) ? 1.0 : 0.45
            winW: root.winW
            winH: root.winH
            icon: "visibility"
            title: "X-Ray Blur"
            subtitle: "Blur the wallpaper instead of windows underneath"

            Behavior on opacity {
              EffectAnimation {
                duration: Motion.durationShort
              }
            }

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: Boolean(Config.blurXray)
              onToggled: Config.toggle("blurXray")
            }
          }

          Item {
            id: appBlurRow
            enabled: Boolean(Config.blurEnabled)
            opacity: Boolean(Config.blurEnabled) ? 1.0 : 0.45
            Layout.fillWidth: true
            Layout.preferredHeight: root.rowHeight

            Behavior on opacity {
              EffectAnimation {
                duration: Motion.durationShort
              }
            }

            InteractiveSurface {
              anchors {
                fill: parent
                leftMargin: -root.sectionSpace
                rightMargin: -root.sectionSpace
              }
              radius: UserInterface.baseRadius
              color: "transparent"
              hoverColor: Theme.subtleTint
              rippleColor: Theme.primary
              pressedScale: 0.99
              interactive: !viewStack.showingSubView && Boolean(Config.blurEnabled)
              onClicked: viewStack.push(Qt.resolvedUrl("AppBlurView.qml"))

              SettingsRow {
                anchors {
                  fill: parent
                  leftMargin: root.sectionSpace
                  rightMargin: root.sectionSpace
                }
                winW: root.winW
                winH: root.winH
                icon: "apps"
                title: "App Blur"
                subtitle: root.appBlurSummary

                Text {
                  text: "chevron_right"
                  font.family: UserInterface.iconFont
                  font.pixelSize: root.rowIconSize
                  color: Theme.text
                }
              }
            }
          }
        }
      }
    }
    }
  }
}
