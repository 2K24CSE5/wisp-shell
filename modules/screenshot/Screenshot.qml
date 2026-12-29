pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.services
import qs.configs

Scope {
  id: screenshotScope

  Modal {
    id: screenshotModal
    namespace: "wisp-screenshot"
    open: ScreenshotService.isOpen
    needsKeyboard: true
    anchoredToRect: ScreenshotService.anchorRect.width > 0
    anchorRect: ScreenshotService.anchorRect
    anchorAbove: !WidgetsService.widgetsAtTop
    cardWidthFor: (w, h) => UserInterface.size(w, h, "batteryWidth")
    cardHeightFor: (w, h) => 0
    onDismissed: ScreenshotService.close()

    Item {
      id: root

      property real winW: 0
      property real winH: 0

      readonly property int layoutSpace: UserInterface.space(winW, winH, "layout")
      readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
      readonly property int gutterSpace: UserInterface.space(winW, winH, "gutter")

      readonly property int headerFontSize: UserInterface.size(winW, winH, "bodyLarge")
      readonly property int iconSize: UserInterface.size(winW, winH, "bodyLarge")
      readonly property int modeIconSize: UserInterface.size(winW, winH, "titleSmall")
      readonly property int labelFontSize: UserInterface.size(winW, winH, "bodyCompact")
      readonly property int subLabelFontSize: UserInterface.size(winW, winH, "labelMedium")

      readonly property var captureModes: [
        {
          id: "region",
          icon: "crop",
          label: "Region"
        },
        {
          id: "screen",
          icon: "screenshot_monitor",
          label: "Screen"
        },
        {
          id: "window",
          icon: "web_asset",
          label: "Window"
        }
      ]

      implicitHeight: bodyLayout.implicitHeight + (layoutSpace * 2)

      ColumnLayout {
        id: bodyLayout
        anchors {
          left: parent.left
          right: parent.right
          top: parent.top
          margins: root.layoutSpace
        }
        spacing: root.sectionSpace

        RowLayout {
          Layout.fillWidth: true
          spacing: root.sectionSpace

          Text {
            Layout.fillWidth: true
            text: "Screenshot"
            font.family: UserInterface.textFont
            font.pixelSize: root.headerFontSize
            font.weight: Font.Bold
            color: Theme.text
            verticalAlignment: Text.AlignVCenter
          }

          InteractiveSurface {
            Layout.preferredWidth: pointerRow.implicitWidth + (root.sectionSpace * 2)
            Layout.preferredHeight: UserInterface.size(root.winW, root.winH, "titleLarge")
            Layout.alignment: Qt.AlignVCenter
            radius: UserInterface.baseRadius
            color: ScreenshotService.showPointer ? Theme.primary : Theme.surface
            hoverColor: ScreenshotService.showPointer ? Theme.primary : Theme.overlay
            rippleColor: ScreenshotService.showPointer ? Theme.background : Theme.primary
            pressedScale: 0.94
            onClicked: ScreenshotService.toggleShowPointer()

            RowLayout {
              id: pointerRow
              anchors.centerIn: parent
              spacing: root.gutterSpace

              Text {
                text: "mouse"
                font.family: UserInterface.iconFont
                font.pixelSize: root.iconSize
                color: ScreenshotService.showPointer ? Theme.background : Theme.muted
              }

              Text {
                text: "Pointer"
                font.family: UserInterface.textFont
                font.pixelSize: root.subLabelFontSize
                font.weight: Font.DemiBold
                color: ScreenshotService.showPointer ? Theme.background : Theme.text
              }
            }
          }
        }

        RowLayout {
          Layout.fillWidth: true
          spacing: root.sectionSpace

          Repeater {
            model: root.captureModes

            delegate: InteractiveSurface {
              id: modeBtn
              required property var modelData

              Layout.fillWidth: true
              implicitHeight: modeCol.implicitHeight + (root.layoutSpace * 2)
              radius: UserInterface.baseRadius
              color: Theme.surface
              hoverColor: Theme.overlay
              rippleColor: Theme.primary
              pressedScale: 0.96
              onClicked: ScreenshotService.capture(modeBtn.modelData.id)

              ColumnLayout {
                id: modeCol
                anchors.centerIn: parent
                spacing: root.gutterSpace

                Text {
                  Layout.alignment: Qt.AlignHCenter
                  text: modeBtn.modelData.icon
                  font.family: UserInterface.iconFont
                  font.pixelSize: root.modeIconSize
                  color: Theme.text
                }

                Text {
                  Layout.alignment: Qt.AlignHCenter
                  text: modeBtn.modelData.label
                  font.family: UserInterface.textFont
                  font.pixelSize: root.labelFontSize
                  font.weight: Font.Medium
                  color: Theme.text
                }
              }
            }
          }
        }
      }
    }
  }

  // qmllint disable uncreatable-type
  PanelWindow {
    id: regionOverlay
    visible: ScreenshotService.selectingRegion && ScreenshotService.regionImagePath.length > 0
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "wisp-screenshot-region"
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    anchors {
      top: true
      bottom: true
      left: true
      right: true
    }

    property bool dragging: false
    property string dragMode: "new"
    property real dragAnchorX: 0
    property real dragAnchorY: 0
    property real origX: 0
    property real origY: 0
    property real origW: 0
    property real origH: 0
    property real startX: 0
    property real startY: 0
    property real endX: 0
    property real endY: 0
    property bool overlayShown: false

    readonly property real selX: Math.min(startX, endX)
    readonly property real selY: Math.min(startY, endY)
    readonly property real selW: Math.abs(endX - startX)
    readonly property real selH: Math.abs(endY - startY)
    readonly property bool hasSelection: selW >= 4 && selH >= 4

    readonly property real scaleX: (width > 0 && rawImg.implicitWidth > 0) ? (rawImg.implicitWidth / width) : 1.0
    readonly property real scaleY: (height > 0 && rawImg.implicitHeight > 0) ? (rawImg.implicitHeight / height) : 1.0
    readonly property int cropX: Math.max(0, Math.round(selX * scaleX))
    readonly property int cropY: Math.max(0, Math.round(selY * scaleY))
    readonly property int cropW: Math.max(1, Math.min(rawImg.implicitWidth - cropX, Math.round(selW * scaleX)))
    readonly property int cropH: Math.max(1, Math.min(rawImg.implicitHeight - cropY, Math.round(selH * scaleY)))

    onVisibleChanged: {
      if (visible) {
        dragging = false;
        dragMode = "new";
        startX = 0;
        startY = 0;
        endX = 0;
        endY = 0;
        overlayShown = false;
        Qt.callLater(() => {
          overlayShown = true;
          overlayKeyFocus.forceActiveFocus();
        });
      } else {
        overlayShown = false;
      }
    }

    function saveSelection(): void {
      if (!hasSelection || rawImg.status !== Image.Ready) {
        ScreenshotService.cancelRegion();
        return;
      }
      const outPath = ScreenshotService.makeOutputPath();
      cropImg.sourceClipRect = Qt.rect(cropX, cropY, cropW, cropH);
      cropImg.width = cropW;
      cropImg.height = cropH;
      cropImg.grabToImage(result => {
        result.saveToFile(outPath);
        ScreenshotService.finishRegionSaved(outPath);
      }, Qt.size(cropW, cropH));
    }

    function detectDragMode(mx: real, my: real): string {
      if (!hasSelection)
        return "new";
      const tol = 14;
      const nearL = Math.abs(mx - selX) <= tol;
      const nearR = Math.abs(mx - (selX + selW)) <= tol;
      const nearT = Math.abs(my - selY) <= tol;
      const nearB = Math.abs(my - (selY + selH)) <= tol;
      if (nearL && nearT)
        return "tl";
      if (nearR && nearT)
        return "tr";
      if (nearL && nearB)
        return "bl";
      if (nearR && nearB)
        return "br";
      if (mx >= selX && mx <= selX + selW && my >= selY && my <= selY + selH)
        return "move";
      return "new";
    }

    Item {
      id: overlayKeyFocus
      anchors.fill: parent
      focus: true
      opacity: regionOverlay.overlayShown ? 1.0 : 0.0

      Behavior on opacity {
        EffectAnimation {}
      }

      Keys.onEscapePressed: {
        if (regionOverlay.hasSelection) {
          regionOverlay.dragging = false;
          regionOverlay.startX = 0;
          regionOverlay.startY = 0;
          regionOverlay.endX = 0;
          regionOverlay.endY = 0;
        } else {
          ScreenshotService.cancelRegion();
        }
      }
      Keys.onReturnPressed: regionOverlay.saveSelection()
      Keys.onEnterPressed: regionOverlay.saveSelection()
      Keys.onSpacePressed: regionOverlay.saveSelection()

      Image {
        id: rawImg
        anchors.fill: parent
        source: ScreenshotService.regionImagePath
        fillMode: Image.Stretch
        cache: false
      }

      Image {
        id: cropImg
        x: -10000
        y: -10000
        source: ScreenshotService.regionImagePath
        cache: false
        smooth: false
        visible: true
      }

      Rectangle {
        visible: !regionOverlay.hasSelection
        anchors.fill: parent
        color: Qt.rgba(Theme.background.r, Theme.background.g, Theme.background.b, 0.55)
      }

      Item {
        visible: regionOverlay.hasSelection
        anchors.fill: parent

        Rectangle {
          x: 0
          y: 0
          width: parent.width
          height: regionOverlay.selY
          color: Qt.rgba(Theme.background.r, Theme.background.g, Theme.background.b, 0.58)
        }

        Rectangle {
          x: 0
          y: regionOverlay.selY + regionOverlay.selH
          width: parent.width
          height: Math.max(0, parent.height - y)
          color: Qt.rgba(Theme.background.r, Theme.background.g, Theme.background.b, 0.58)
        }

        Rectangle {
          x: 0
          y: regionOverlay.selY
          width: regionOverlay.selX
          height: regionOverlay.selH
          color: Qt.rgba(Theme.background.r, Theme.background.g, Theme.background.b, 0.58)
        }

        Rectangle {
          x: regionOverlay.selX + regionOverlay.selW
          y: regionOverlay.selY
          width: Math.max(0, parent.width - x)
          height: regionOverlay.selH
          color: Qt.rgba(Theme.background.r, Theme.background.g, Theme.background.b, 0.58)
        }

        Rectangle {
          x: regionOverlay.selX
          y: regionOverlay.selY
          width: regionOverlay.selW
          height: regionOverlay.selH
          radius: Math.min(UserInterface.baseRadius, Math.min(width, height) * 0.25)
          color: "transparent"
          border.width: 2
          border.color: Theme.primary
        }

        Repeater {
          model: [
            { cx: regionOverlay.selX, cy: regionOverlay.selY },
            { cx: regionOverlay.selX + regionOverlay.selW, cy: regionOverlay.selY },
            { cx: regionOverlay.selX, cy: regionOverlay.selY + regionOverlay.selH },
            { cx: regionOverlay.selX + regionOverlay.selW, cy: regionOverlay.selY + regionOverlay.selH }
          ]

          delegate: Rectangle {
            required property var modelData
            readonly property real handleSize: UserInterface.size(regionOverlay.width, regionOverlay.height, "labelSmall")
            width: handleSize
            height: handleSize
            radius: handleSize * 0.5
            x: modelData.cx - width * 0.5
            y: modelData.cy - height * 0.5
            color: Theme.primary
            border.width: 2
            border.color: Theme.background
          }
        }
      }

      MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: {
          if (regionOverlay.dragging)
            return regionOverlay.dragMode === "move" ? Qt.ClosedHandCursor : Qt.CrossCursor;
          const m = regionOverlay.detectDragMode(mouseX, mouseY);
          if (m === "tl" || m === "br")
            return Qt.SizeFDiagCursor;
          if (m === "tr" || m === "bl")
            return Qt.SizeBDiagCursor;
          if (m === "move")
            return Qt.OpenHandCursor;
          return Qt.CrossCursor;
        }
        onDoubleClicked: mouse => {
          if (mouse.button === Qt.LeftButton && regionOverlay.detectDragMode(mouse.x, mouse.y) === "move")
            regionOverlay.saveSelection();
        }
        onPressed: mouse => {
          if (mouse.button === Qt.RightButton) {
            ScreenshotService.cancelRegion();
            return;
          }
          regionOverlay.dragging = true;
          regionOverlay.dragMode = regionOverlay.detectDragMode(mouse.x, mouse.y);
          regionOverlay.dragAnchorX = mouse.x;
          regionOverlay.dragAnchorY = mouse.y;
          regionOverlay.origX = regionOverlay.selX;
          regionOverlay.origY = regionOverlay.selY;
          regionOverlay.origW = regionOverlay.selW;
          regionOverlay.origH = regionOverlay.selH;
          if (regionOverlay.dragMode === "new") {
            regionOverlay.startX = mouse.x;
            regionOverlay.startY = mouse.y;
            regionOverlay.endX = mouse.x;
            regionOverlay.endY = mouse.y;
          }
        }
        onPositionChanged: mouse => {
          if (!regionOverlay.dragging)
            return;
          const mode = regionOverlay.dragMode;
          const mx = Math.max(0, Math.min(parent.width, mouse.x));
          const my = Math.max(0, Math.min(parent.height, mouse.y));
          if (mode === "new") {
            regionOverlay.endX = mx;
            regionOverlay.endY = my;
          } else if (mode === "move") {
            const dx = mouse.x - regionOverlay.dragAnchorX;
            const dy = mouse.y - regionOverlay.dragAnchorY;
            const nx = Math.max(0, Math.min(parent.width - regionOverlay.origW, regionOverlay.origX + dx));
            const ny = Math.max(0, Math.min(parent.height - regionOverlay.origH, regionOverlay.origY + dy));
            regionOverlay.startX = nx;
            regionOverlay.startY = ny;
            regionOverlay.endX = nx + regionOverlay.origW;
            regionOverlay.endY = ny + regionOverlay.origH;
          } else if (mode === "tl") {
            regionOverlay.startX = mx;
            regionOverlay.startY = my;
            regionOverlay.endX = regionOverlay.origX + regionOverlay.origW;
            regionOverlay.endY = regionOverlay.origY + regionOverlay.origH;
          } else if (mode === "tr") {
            regionOverlay.startX = regionOverlay.origX;
            regionOverlay.startY = my;
            regionOverlay.endX = mx;
            regionOverlay.endY = regionOverlay.origY + regionOverlay.origH;
          } else if (mode === "bl") {
            regionOverlay.startX = mx;
            regionOverlay.startY = regionOverlay.origY;
            regionOverlay.endX = regionOverlay.origX + regionOverlay.origW;
            regionOverlay.endY = my;
          } else if (mode === "br") {
            regionOverlay.startX = regionOverlay.origX;
            regionOverlay.startY = regionOverlay.origY;
            regionOverlay.endX = mx;
            regionOverlay.endY = my;
          }
        }
        onReleased: mouse => {
          if (mouse.button !== Qt.LeftButton || !regionOverlay.dragging)
            return;
          regionOverlay.dragging = false;
        }
      }

      RowLayout {
        id: actionBar
        visible: regionOverlay.hasSelection && !regionOverlay.dragging
        readonly property int sectionPad: UserInterface.space(regionOverlay.width, regionOverlay.height, "section")
        readonly property int gutterPad: UserInterface.space(regionOverlay.width, regionOverlay.height, "gutter")

        x: Math.max(sectionPad, Math.min(parent.width - width - sectionPad, regionOverlay.selX))
        y: regionOverlay.selY > (height + sectionPad * 1.5) ? (regionOverlay.selY - height - sectionPad) : Math.min(parent.height - height - sectionPad, regionOverlay.selY + regionOverlay.selH + sectionPad)
        spacing: gutterPad
        readonly property int pillHeight: UserInterface.size(regionOverlay.width, regionOverlay.height, "titleMedium")

        InteractiveSurface {
          Layout.alignment: Qt.AlignVCenter
          topLeftRadius: UserInterface.baseRadius
          bottomLeftRadius: UserInterface.baseRadius
          topRightRadius: UserInterface.innerRadius
          bottomRightRadius: UserInterface.innerRadius
          color: Theme.primary
          hoverColor: Qt.lighter(Theme.primary, 1.1)
          rippleColor: Theme.background
          pressedScale: 0.94
          Layout.preferredWidth: captureLabel.implicitWidth + (actionBar.sectionPad * 2.5)
          Layout.preferredHeight: actionBar.pillHeight
          onClicked: regionOverlay.saveSelection()

          Text {
            id: captureLabel
            anchors.centerIn: parent
            text: "Capture"
            font.family: UserInterface.textFont
            font.pixelSize: UserInterface.size(regionOverlay.width, regionOverlay.height, "bodyCompact")
            font.weight: Font.DemiBold
            color: Theme.background
            verticalAlignment: Text.AlignVCenter
          }
        }

        InteractiveSurface {
          Layout.alignment: Qt.AlignVCenter
          topLeftRadius: UserInterface.innerRadius
          bottomLeftRadius: UserInterface.innerRadius
          topRightRadius: UserInterface.baseRadius
          bottomRightRadius: UserInterface.baseRadius
          color: Theme.background
          hoverColor: Theme.surface
          rippleColor: Theme.primary
          pressedScale: 0.94
          Layout.preferredWidth: cancelLabel.implicitWidth + (actionBar.sectionPad * 2.5)
          Layout.preferredHeight: actionBar.pillHeight
          onClicked: ScreenshotService.cancelRegion()

          Text {
            id: cancelLabel
            anchors.centerIn: parent
            text: "Cancel"
            font.family: UserInterface.textFont
            font.pixelSize: UserInterface.size(regionOverlay.width, regionOverlay.height, "bodyCompact")
            font.weight: Font.Medium
            color: Theme.muted
            verticalAlignment: Text.AlignVCenter
          }
        }
      }

      Rectangle {
        visible: !regionOverlay.hasSelection
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: UserInterface.space(regionOverlay.width, regionOverlay.height, "layout") * 2
        radius: UserInterface.baseRadius
        color: Theme.background
        readonly property int sectionPad: UserInterface.space(regionOverlay.width, regionOverlay.height, "section")
        width: hintRow.implicitWidth + (sectionPad * 2)
        height: hintRow.implicitHeight + (sectionPad * 2)

        RowLayout {
          id: hintRow
          anchors.centerIn: parent
          spacing: UserInterface.space(regionOverlay.width, regionOverlay.height, "section")

          Text {
            text: "crop"
            font.family: UserInterface.iconFont
            font.pixelSize: UserInterface.size(regionOverlay.width, regionOverlay.height, "bodyLarge")
            color: Theme.text
            verticalAlignment: Text.AlignVCenter
            Layout.alignment: Qt.AlignVCenter
          }

          Text {
            text: "Drag to select region"
            font.family: UserInterface.textFont
            font.pixelSize: UserInterface.size(regionOverlay.width, regionOverlay.height, "bodyCompact")
            font.weight: Font.Medium
            color: Theme.text
            verticalAlignment: Text.AlignVCenter
            Layout.alignment: Qt.AlignVCenter
          }

          Rectangle {
            radius: UserInterface.baseRadius
            color: Theme.surface
            Layout.alignment: Qt.AlignVCenter
            Layout.preferredWidth: escHint.implicitWidth + (UserInterface.space(regionOverlay.width, regionOverlay.height, "section") * 2)
            Layout.preferredHeight: escHint.implicitHeight + (UserInterface.space(regionOverlay.width, regionOverlay.height, "gutter") * 3)

            Text {
              id: escHint
              anchors.centerIn: parent
              text: "Esc to cancel"
              font.family: UserInterface.textFont
              font.pixelSize: UserInterface.size(regionOverlay.width, regionOverlay.height, "labelMedium")
              font.weight: Font.Medium
              color: Theme.muted
              verticalAlignment: Text.AlignVCenter
            }
          }
        }
      }
    }
  }
}
