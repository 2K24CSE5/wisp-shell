pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import qs.configs
import qs.services

Singleton {
  id: root

  readonly property var actions: [
    {
      id: "lock",
      icon: "lock",
      title: "Lock",
      subtitle: "Lock the screen",
      danger: false
    },
    {
      id: "suspend",
      icon: "bedtime",
      title: "Suspend",
      subtitle: "Put the system to sleep",
      danger: false
    },
    {
      id: "logout",
      icon: "logout",
      title: "Log Out",
      subtitle: "End the current session",
      danger: false
    },
    {
      id: "reboot",
      icon: "restart_alt",
      title: "Restart",
      subtitle: "Reboot the system",
      danger: false
    },
    {
      id: "shutdown",
      icon: "power_settings_new",
      title: "Shut Down",
      subtitle: "Power off the system",
      danger: true
    }
  ]

  function run(actionId: string): void {
    QuickSettingsService.closePopups();
    QuickSettingsService.close();

    if (actionId === "lock") {
      LockscreenService.lock();
      return;
    }
    if (actionId === "suspend") {
      if (Config.lockOnSuspend && !LockscreenService.locked)
        LockscreenService.lock();
      actionProc.command = ["systemctl", "suspend"];
      actionProc.running = true;
      return;
    }
    if (actionId === "logout") {
      actionProc.command = ["niri", "msg", "action", "quit", "--skip-confirmation"];
      actionProc.running = true;
      return;
    }
    if (actionId === "reboot") {
      actionProc.command = ["systemctl", "reboot"];
      actionProc.running = true;
      return;
    }
    if (actionId === "shutdown") {
      actionProc.command = ["systemctl", "poweroff"];
      actionProc.running = true;
    }
  }

  Process {
    id: actionProc
  }

  IpcHandler {
    target: "power"

    function run(actionId: string): void {
      root.run(actionId);
    }
  }
}
