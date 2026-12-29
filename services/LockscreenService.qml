pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam
import qs.configs

Singleton {
  id: root

  property bool locked: false
  property bool unlocking: false
  property bool authenticating: false
  property bool failed: false
  property string pendingPassword: ""
  property int lockVersion: 0

  readonly property string currentUser: Quickshell.env("USER") || ""

  Timer {
    id: unlockTimer
    interval: Motion.durationMedium
    repeat: false
    onTriggered: {
      root.unlocking = false;
      root.locked = false;
    }
  }

  function lock(): void {
    if (locked)
      return;
    unlockTimer.stop();
    unlocking = false;
    failed = false;
    authenticating = false;
    pendingPassword = "";
    lockVersion += 1;
    locked = true;
  }

  function clearError(): void {
    failed = false;
  }

  function submit(password: string): void {
    if (!locked || authenticating || password.length === 0)
      return;
    failed = false;
    authenticating = true;
    pendingPassword = password;
    if (pam.active)
      pam.abort();
    const started = pam.start();
    if (!started) {
      pendingPassword = "";
      authenticating = false;
      failed = true;
    }
  }

  PamContext {
    id: pam
    config: "login"
    user: root.currentUser

    onPamMessage: {
      if (responseRequired) {
        const value = root.pendingPassword;
        root.pendingPassword = "";
        respond(value);
      }
    }

    onCompleted: result => {
      root.pendingPassword = "";
      root.authenticating = false;
      if (result === PamResult.Success) {
        root.failed = false;
        root.unlocking = true;
        unlockTimer.restart();
      } else {
        root.failed = true;
      }
    }

    onError: () => {
      root.pendingPassword = "";
      root.authenticating = false;
      root.failed = true;
    }
  }

  IpcHandler {
    target: "lockscreen"

    function lock(): void {
      root.lock();
    }

    function isLocked(): bool {
      return root.locked;
    }
  }
}
