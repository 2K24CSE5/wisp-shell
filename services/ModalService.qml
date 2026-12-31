pragma Singleton
import Quickshell
import QtQuick
import qs.configs
import qs.services

Singleton {
  id: root
  property var modals: []
  property var activeModal: null
  property int enterDelay: 0
  property bool readyToDismissOnFocusChange: false
  property int focusSuppressCount: 0
  readonly property bool hasOpenModal: activeModal !== null && Boolean(activeModal.open)

  function beginFocusSuppress(): void {
    focusSuppressCount += 1;
    restartFocusGuard();
  }

  function endFocusSuppress(): void {
    focusSuppressCount = Math.max(0, focusSuppressCount - 1);
    if (focusSuppressCount === 0) {
      postSuppressGuard.restart();
      restartFocusGuard();
    }
  }

  function restartFocusGuard() {
    readyToDismissOnFocusChange = false;
    if (activeModal)
      focusGuardTimer.restart();
    else
      focusGuardTimer.stop();
  }

  function indexOfModal(modal) {
    return modal ? modals.indexOf(modal) : -1;
  }

  function findNextOpenModal(excludeModal) {
    for (let i = modals.length - 1; i >= 0; i--) {
      const candidate = modals[i];
      if (candidate && candidate !== excludeModal && candidate.open)
        return candidate;
    }
    return null;
  }

  function prepareEnter(incoming) {
    const hasOutgoing = modals.some(m => m && m !== incoming && m.presented);
    enterDelay = hasOutgoing ? Motion.durationShort : 0;
  }

  function register(modal) {
    if (!modal || indexOfModal(modal) !== -1)
      return;
    modals.push(modal);
    if (modal.open)
      claim(modal);
  }

  function unregister(modal) {
    const idx = indexOfModal(modal);
    if (idx !== -1)
      modals.splice(idx, 1);
    if (activeModal === modal) {
      activeModal = findNextOpenModal(null);
      restartFocusGuard();
    }
  }

  function claim(modal) {
    if (!modal)
      return;
    if (indexOfModal(modal) === -1)
      modals.push(modal);

    prepareEnter(modal);

    for (let i = 0; i < modals.length; i++) {
      const other = modals[i];
      if (other && other !== modal && other.open)
        other.dismissed();
    }

    activeModal = modal;
    restartFocusGuard();
  }

  function release(modal) {
    if (activeModal !== modal)
      return;
    const next = findNextOpenModal(modal);
    if (next)
      prepareEnter(next);
    activeModal = next;
    restartFocusGuard();
  }

  function dismissActive() {
    if (activeModal && activeModal.open)
      activeModal.dismissed();
  }

  Timer {
    id: focusGuardTimer
    interval: 150
    repeat: false
    onTriggered: root.readyToDismissOnFocusChange = true
  }

  Timer {
    id: postSuppressGuard
    interval: 450
    repeat: false
  }

  Connections {
    target: WidgetsService
    function onPointerOverWidgetChanged() {
      if (root.activeModal && root.activeModal.open)
        root.restartFocusGuard();
    }
  }

  Connections {
    target: ScreenshotService
    function onIsOpenChanged() {
      if (!ScreenshotService.isOpen)
        postSuppressGuard.restart();
      root.restartFocusGuard();
    }
  }

  Connections {
    target: PolkitService
    function onIsOpenChanged() {
      if (!PolkitService.isOpen)
        postSuppressGuard.restart();
      root.restartFocusGuard();
    }
  }

  Connections {
    target: NiriService
    function onActiveWindowChanged() {
      if (WidgetsService.pointerOverWidget || root.focusSuppressCount > 0 || postSuppressGuard.running)
        return;
      if (ScreenshotService.isOpen || PolkitService.isOpen)
        return;
      if (root.activeModal && root.activeModal.open && root.activeModal.closeOnBackdropClick && root.readyToDismissOnFocusChange) {
        root.dismissActive();
      }
    }
  }
}
