# Wisp Shell Conventions

## Components & QML Patterns
- **Keep logic in `services/`**: All business/state logic, process execution, config mutations, and data transforms belong in `services/`. Keep `modules/` and `components/` focused on presentation, bindings, and forwarding user actions to service methods/signals.

Before building any new UI control, list, input, or animation, inspect `components/` and reuse existing components instead of reimplementing them inline:

- **Layout & Navigation**: `ViewStack`, `Header`, `SmoothScroll`, `SettingsSection` (supports `headerAction: Component`), `SettingsRow`, `ExpandableSection`, `Modal`, `OverlayPanel`, `Surface`, `Widget`.
- **Controls & Inputs**: `Toggle`, `SegmentedControl`, `Selector`, `IconButton`, `ActionTile`, `SliderCard`, `ConfirmActions`, `PasswordInput`, `ColorPicker`, `SwatchPicker`, `InteractiveSurface`, `CapsuleBar`, `MediaControls`.
- **Feedback & Decoration**: `EmptyState`, `LoadingIndicator`, `Ripple`, `AppIcon`, `WispLogo`, `DirectionalSwapAnimation`, `AnimatedCounter`.
- **Lists**: Use `AnimatedListView` with `ScriptModel { values: ...; objectProp: "..." }` when items add, remove, or reorder dynamically. For fixed-length lists updated in place without losing animations, bind `Repeater.model` to `array.length`.
- **Preserve bindings**: Reusable controls must emit signals without overwriting bound properties (e.g., `Toggle` emits `toggled(!checked)` instead of assigning `checked = !checked`).
- **Bound components**: Add `pragma ComponentBehavior: Bound` at the top of any QML file that defines `Component`, `Repeater`, or `delegate:` blocks, declare `required property` inside delegates, and qualify `modelData` via the delegate `id` (e.g., `rowDelegate.modelData`).
- **Performance & readability**: Extract repeated inline visual blocks into local `component`s instead of duplicating markup, and avoid `ShaderEffectSource { live: true }` on static textures (prefer `live: false` with `scheduleUpdate()` on geometry/visibility changes).
- **Top-level windows**: `Repeater` inside `Scope` does not instantiate top-level `PanelWindow`s — use `Variants`.
- **Gadget animations**: `PanelWindow.margins` is a gadget and cannot have `Behavior on margins.top` directly; animate a separate `property real` instead.
- **Popups & overlays**: Build new popups/cards on top of `Modal` or `OverlayPanel` and route state through `services/ModalService.qml` instead of creating ad-hoc `PanelWindow`s.
- **Keep `shell.qml` minimal**: Only wire top-level module registration, globals, and eager singleton startup (`void NiriConfig;`, `void ThemeService;`) inside `Component.onCompleted`.
- **Formatting**: Follow `.qmlformat.ini` (`IndentWidth=2`).
- **No dead code or unused compatibility shims**: Remove unused properties, helpers, and backward-compatibility fallbacks during refactors unless explicitly asked to keep them.

## Animations
- Use `Motion.duration*` and `Motion.*` curves/springs from `configs/Motion.qml` instead of hardcoded durations or inline bezier arrays (`Motion` scales automatically with `Config.animationSpeed` and `Config.animationStyle`).
- Use `SpatialAnimation {}` for position, translate, and scale `Behavior` transitions (these may overshoot under `Bouncy` / `Elastic` motion styles).
- Use `EffectAnimation {}` for opacity, radius, visual effects, and bounded size/height/width/progress `Behavior` transitions (never overshoots).
- Avoid raw `NumberAnimation` in `Behavior` blocks (use raw `NumberAnimation` only in imperative `ParallelAnimation`/`SequentialAnimation` blocks with explicit targets, binding `easing.bezierCurve` to `Motion.expressiveSpatial` / `Motion.expressiveEffects` instead of hardcoded `Easing.OutCubic`).
- Prefer GPU-only `transform: Translate` over animating `anchors.*Margin` for floating overlays.
- Use `ExpandableSection` for vertical expand/collapse blocks instead of manual `Item` + height/opacity wrappers; pass `targetHeight: root.rowHeight` when wrapping a single `SettingsRow` since `SettingsRow` sets `Layout.preferredHeight` rather than `implicitHeight`.
- Use `AnimatedCounter` for numeric readouts (bytes, percentages, counters) that should interpolate smoothly with `tnum` tabular numerals.

## Theme, Blur & Sizing
- **Consistent design & layer tokens**: Always use `Theme` color/tint/blur tokens and `UserInterface` sizing/radius tokens consistently — avoid hardcoded colors, inline `Qt.rgba(...)` tints, or ad-hoc pixel/radius values.
- **Layer stack**: Respect the hierarchy `Theme.background` → `Theme.surface` → `Theme.overlay` → `Theme.subtle` / `Theme.muted` without skipping or mixing layers. `Header` sits directly on `Theme.background`, so its back button and trailing `IconButton`s must use `Theme.surfaceBackdrop` (Layer 1), not `IconButton`'s default `Theme.overlayBackdrop` (Layer 2).
- On modals and panels, use backdrop tokens (`Theme.surfaceBackdrop`, `Theme.overlayBackdrop`, `Theme.subtleTint`, `Theme.primaryBackdrop`, `Theme.warningBackdrop`, `Theme.infoBackdrop`, `Theme.errorBackdrop`). For overview-backdrop widgets, use `Theme.glassSurface`, `Theme.glassOverlay`, and `Theme.glassPrimary`.
- Derive glass colors directly from `activeScheme.*` via `Theme.withAlpha(col, a)` to avoid chained `ColorAnimation` stutter on Light ↔ Dark switches.
- Do not call `UserInterface.size(winW, winH, ...)` or `UserInterface.space(winW, winH, ...)` directly inside bindings or child items — declare descriptive named properties at the top of the file (e.g., `readonly property real rowHeight: UserInterface.size(...)`) and reference those variables throughout the component. Reuse existing `UserInterface` width/size roles directly, or add a new named role in `configs/UserInterface.qml` when creating something new, instead of ad-hoc padding arithmetic (e.g., `width + layoutSpace * 4`). Always use `UserInterface.baseRadius` for rounded elements; for segmented pill/button groups, use `UserInterface.innerRadius` on touching inner seams and `UserInterface.baseRadius` on outer edges.
- **Blurred `PanelWindow` rules**:
  - Size blurred windows tightly — never blur full-screen transparent `PanelWindow`s.
  - When a `scrimWindow` shares `WlrLayer.Top` with a card `PanelWindow`, cut out the card input `Region` using `Intersection.Subtract` so clicks aren't swallowed.
  - Disable QML fade/scale/height behaviors on blurred layers when `Config.blurEnabled` is on (Niri `26.12` still has no `layer-open-close` animation).
  - For app blur, use a single unified Niri `window-rule` with `opacity` matching `Theme.activeBlur.backdrop` and `background-effect { blur true; xray ... }` rather than per-app GTK/Qt/Neovim overrides.
  - Keep `Theme.glass*` tokens strictly for overview-backdrop widgets; all other shell surfaces (modals, panels, cards, lockscreen) must use the `Theme.backdrop` → `Theme.surfaceBackdrop` → `Theme.overlayBackdrop` → `Theme.subtleTint` stack and follow `Config.blurEnabled` / `Theme.activeBlur`.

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
- Format requested commit messages in a ```` ```text ```` code block using `feat:`, `fix:`, `refactor:`, `perf:`, `style:`, `docs:`, or `chore:` with no scope.
