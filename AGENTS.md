# Wisp Shell Conventions

## Components & QML Patterns
- **Keep logic in `services/`**: All business/state logic, process execution, config mutations, and data transforms belong in `services/`. Keep `modules/` and `components/` focused on presentation, bindings, and forwarding user actions to service methods/signals.

Before building any new UI control, list, input, or animation, inspect `components/` and reuse existing components instead of reimplementing them inline:

- **Layout & Navigation**: `ViewStack`, `Header`, `SmoothScroll`, `SettingsSection` (supports `headerAction: Component`), `SettingsRow`, `Modal`, `OverlayPanel`, `Surface`, `Widget`.
- **Controls & Inputs**: `Toggle`, `SegmentedControl`, `Selector`, `Stepper`, `IconButton`, `ActionTile`, `SliderCard`, `ConfirmPair`, `ConfirmActions`, `PasswordInput`, `ColorPicker`, `SwatchPicker`, `InteractiveSurface`, `CapsuleBar`, `MediaControls`.
- **Feedback & Decoration**: `EmptyState`, `LoadingIndicator`, `Ripple`, `AppIcon`, `WispLogo`, `DirectionalSwapAnimation`.
- **Lists**: Use `AnimatedListView` with `ScriptModel { values: ...; objectProp: "..." }` when items add, remove, or reorder dynamically. For fixed-length lists updated in place without losing animations, bind `Repeater.model` to `array.length`.
- **Preserve bindings**: Reusable controls must emit signals without overwriting bound properties (e.g., `Toggle` emits `toggled(!checked)` instead of assigning `checked = !checked`).
- **Bound components**: Add `pragma ComponentBehavior: Bound` at the top of any QML file that defines `Component`, `Repeater`, or `delegate:` blocks, declare `required property` inside delegates, and qualify `modelData` via the delegate `id` (e.g., `rowDelegate.modelData`).
- **Top-level windows**: `Repeater` inside `Scope` does not instantiate top-level `PanelWindow`s — use `Variants`.
- **Gadget animations**: `PanelWindow.margins` is a gadget and cannot have `Behavior on margins.top` directly; animate a separate `property real` instead.
- **Popups & overlays**: Build new popups/cards on top of `Modal` or `OverlayPanel` and route state through `services/ModalService.qml` instead of creating ad-hoc `PanelWindow`s.
- **Keep `shell.qml` minimal**: Only wire top-level module registration, globals, and eager singleton startup (`void NiriConfig;`, `void ThemeService;`) inside `Component.onCompleted`.
- **Formatting**: Follow `.qmlformat.ini` (`IndentWidth=2`).
- **No dead code or unused compatibility shims**: Remove unused properties, helpers, and backward-compatibility fallbacks during refactors unless explicitly asked to keep them.

## Animations
- Use `Motion.duration*` and `Motion.*` curves/springs from `configs/Motion.qml` instead of hardcoded durations or inline bezier arrays.
- Use `SpatialAnimation {}` for layout, position, size, height, and scale `Behavior` transitions.
- Use `EffectAnimation {}` for opacity, radius, and visual effect `Behavior` transitions.
- Avoid raw `NumberAnimation` in `Behavior` blocks (use raw `NumberAnimation` only in imperative `ParallelAnimation`/`SequentialAnimation` blocks with explicit targets or custom curves).
- Prefer GPU-only `transform: Translate` over animating `anchors.*Margin` for floating overlays.
- When wrapping `SettingsRow` inside an `Item` for expand/collapse animations, set the height explicitly (`root.rowHeight`) since `SettingsRow` sets `Layout.preferredHeight` rather than `implicitHeight`.

## Theme, Blur & Sizing
- **Consistent design & layer tokens**: Always use `Theme` color/tint/blur tokens and `UserInterface` sizing/radius tokens consistently — avoid hardcoded colors, inline `Qt.rgba(...)` tints, or ad-hoc pixel/radius values.
- **Layer stack**: Respect the hierarchy `Theme.background` → `Theme.surface` → `Theme.overlay` → `Theme.subtle` / `Theme.muted` without skipping or mixing layers.
- On modals and panels, use backdrop tokens (`Theme.surfaceBackdrop`, `Theme.overlayBackdrop`, `Theme.subtleTint`, `Theme.primaryBackdrop`, `Theme.warningBackdrop`, `Theme.infoBackdrop`, `Theme.errorBackdrop`). For overview-backdrop widgets, use `Theme.glassSurface`, `Theme.glassOverlay`, and `Theme.glassPrimary`.
- Derive glass colors directly from `activeScheme.*` via `Theme.withAlpha(col, a)` to avoid chained `ColorAnimation` stutter on Light ↔ Dark switches.
- Do not call `UserInterface.size(winW, winH, ...)` or `UserInterface.space(winW, winH, ...)` directly inside bindings or child items — declare descriptive named properties at the top of the file (e.g., `readonly property real rowHeight: UserInterface.size(...)`) and reference those variables throughout the component. Use `UserInterface.baseRadius` on outer edges and `UserInterface.innerRadius` on touching inner seams of segmented pill button groups.
- **Blurred `PanelWindow` rules**:
  - Size blurred windows tightly — never blur full-screen transparent `PanelWindow`s.
  - When a `scrimWindow` shares `WlrLayer.Top` with a card `PanelWindow`, cut out the card input `Region` using `Intersection.Subtract` so clicks aren't swallowed.
  - Disable QML fade/scale/height behaviors on blurred layers when `Config.blurEnabled` is on (Niri `26.12` still has no `layer-open-close` animation).
  - For app blur, use a single unified Niri `window-rule` with `opacity` matching `Theme.activeBlur.backdrop` and `background-effect { blur true; xray ... }` rather than per-app GTK/Qt/Neovim overrides.
  - Lockscreen surfaces and wallpaper backdrop must follow `Config.blurEnabled` / `Theme.activeBlur` and use `Theme.glassSurface` / `Theme.glassOverlay` / `Theme.surfaceBackdrop` instead of opaque `Theme.background` / `Theme.surface` / `Theme.overlay`.

## Niri & Config Generation
- **Paths & persistence**: Use `configs/Directory.qml` for filesystem paths (and its `expand()`, `toFileUrl()`, and `hasValidFileViewPath()` helpers with `Directory.ready`) instead of hardcoded strings, and persist user preferences in `configs/Config.qml`.
- **Settings search & tab sync**: Whenever adding, renaming, or moving a Settings tab or sub-view, update `searchIndex` (and `tabIndex`) in `configs/SettingsOptions.qml`.
- **App/color templates**: Keep external theme templates in `templates/` driven by `services/MatugenService.qml` rather than scattering generated config files inside services.
- Target Niri is `26.12+`. Always validate generated or edited KDL config with `niri validate -c`.
- Rust's `regex` crate (used by Niri) does not support look-around (`(?!...)`); use explicit allowlists in `layer-rule` matchers.
- Use multi-line blocks for KDL `press {}` / `release {}` bind modifiers.
- Inside JS template literals that emit KDL, double-escape regex backslashes (`\\.`) so KDL receives `\.`.
- Guard startup Niri config sync with `Config.loaded` (and a pending-sync flag) so defaults aren't written before `settings.json` finishes loading.
- Display **Scale** is intentionally omitted due to an upstream Qt 6.12.1 SIGSEGV in `QQuickWindow::physicalDpiChanged()` on live scale changes; do not re-add it unless the upstream fix is confirmed.

## Verification & Workflow
- Run `qmllint-qt6` on modified QML files after edits (standalone `Failed to import qs.*` warnings are expected; ensure exit code `0`).
- `Quickshell.watchFiles = false` — **do not restart `wisp-shell`**; the user restarts it manually.
- Format requested commit messages in a ```` ```text ```` code block using `feat:`, `fix:`, or `refactor:` with no scope.
