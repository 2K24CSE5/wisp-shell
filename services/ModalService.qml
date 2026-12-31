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
  property bool nonExclusiveOpen: false
  readonly property bool hasOpenModal: activeModal !== null && Boolean(activeModal.open)

  signal refocusActiveModal

  function syncNonExclusive(): void {
    const wasOpen = nonExclusiveOpen;
    const any = modals.some(m => m && !m.exclusive && m.open);
    nonExclusiveOpen = any;
    if (wasOpen !== any) {
      restartFocusGuard();
      if (!any && activeModal && activeModal.open)
        refocusActiveModal();
    }
  }

  function restartFocusGuard() {
    readyToDismissOnFocusChange = false;
    if (activeModal || nonExclusiveOpen)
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
      if (candidate && candidate !== excludeModal && candidate.exclusive && candidate.open)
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
    syncNonExclusive();
    if (modal.open && modal.exclusive)
      claim(modal);
  }

  function unregister(modal) {
    const idx = indexOfModal(modal);
    if (idx !== -1)
      modals.splice(idx, 1);
    syncNonExclusive();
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

  function dismissNonExclusive() {
    for (let i = 0; i < modals.length; i++) {
      const m = modals[i];
      if (m && !m.exclusive && m.open)
        m.dismissed();
    }
  }

  Timer {
    id: focusGuardTimer
    interval: 150
    repeat: false
    onTriggered: root.readyToDismissOnFocusChange = true
  }

  Connections {
    target: WidgetsService
    function onPointerOverWidgetChanged() {
      if ((root.activeModal && root.activeModal.open) || root.nonExclusiveOpen)
        root.restartFocusGuard();
    }
  }

  Connections {
    target: NiriService
    function onActiveWindowChanged() {
      if (WidgetsService.pointerOverWidget)
        return;
      if (root.nonExclusiveOpen) {
        if (root.readyToDismissOnFocusChange) {
          root.dismissNonExclusive();
          root.restartFocusGuard();
        }
        return;
      }
      if (root.activeModal && root.activeModal.open && root.activeModal.closeOnBackdropClick && root.readyToDismissOnFocusChange) {
        root.dismissActive();
      }
    }
  }
}
