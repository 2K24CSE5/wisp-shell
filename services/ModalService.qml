pragma Singleton
import Quickshell
import QtQuick
import qs.configs

Singleton {
  id: root

  property var modals: []
  property var activeModal: null
  property int enterDelay: 0

  readonly property bool hasOpenModal: activeModal !== null && Boolean(activeModal.open)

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
    if (activeModal === modal)
      activeModal = findNextOpenModal(null);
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
  }

  function release(modal) {
    if (activeModal !== modal)
      return;
    const next = findNextOpenModal(modal);
    if (next)
      prepareEnter(next);
    activeModal = next;
  }

  function closeAll() {
    for (let i = 0; i < modals.length; i++) {
      const m = modals[i];
      if (m && m.open)
        m.dismissed();
    }
  }
}
