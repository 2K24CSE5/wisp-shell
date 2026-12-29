pragma ComponentBehavior: Bound
import QtQuick
import qs.configs
import qs.services
import qs.components

SegmentedIconGroup {
  id: root

  property bool showExtraControls: true
  property bool highlightPlayWhenIdle: true

  readonly property bool showShuffle: root.showExtraControls && MediaService.canShuffle
  readonly property bool showRepeat: root.showExtraControls && MediaService.canRepeat

  items: {
    const out = [];
    if (root.showShuffle) {
      out.push({
        key: "shuffle",
        icon: "shuffle",
        active: MediaService.shuffle
      });
    }
    out.push({
      key: "previous",
      icon: "skip_previous",
      active: false
    });
    out.push({
      key: "play",
      icon: MediaService.isPlaying ? "pause" : "play_arrow",
      active: root.highlightPlayWhenIdle || MediaService.hasPlayer
    });
    out.push({
      key: "next",
      icon: "skip_next",
      active: false
    });
    if (root.showRepeat) {
      out.push({
        key: "repeat",
        icon: MediaService.loopStatus === "track" ? "repeat_one" : "repeat",
        active: MediaService.loopStatus !== "none"
      });
    }
    return out;
  }

  onTriggered: key => {
    if (key === "shuffle")
      MediaService.toggleShuffle();
    else if (key === "previous")
      MediaService.previous();
    else if (key === "play")
      MediaService.togglePlay();
    else if (key === "next")
      MediaService.next();
    else if (key === "repeat")
      MediaService.cycleRepeat();
  }
}
