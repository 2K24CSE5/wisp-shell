pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.components
import qs.configs
import qs.services

Modal {
  id: clipboardModal

  open: ClipboardService.isOpen
  namespace: "wisp-clipboard"
  closeOnBackdropClick: true
  closeOnEscape: true
  needsKeyboard: true
  anchoredToRect: ClipboardService.anchorRect.width > 0 && ClipboardService.anchorRect.height > 0
  anchorRect: ClipboardService.anchorRect
  anchorAbove: true
  cardWidthFor: (w, h) => UserInterface.size(w, h, "clipboardWidth")
  cardHeightFor: (w, h) => UserInterface.size(w, h, "clipboardHeight")

  onDismissed: ClipboardService.close()
  onOpenedOnPrimary: item => {
    if (item && typeof item.focusInput === "function")
      item.focusInput();
  }

  ColumnLayout {
    id: bodyLayout
    property real winW: 0
    property real winH: 0

    readonly property int layoutSpace: UserInterface.space(winW, winH, "layout")
    readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
    readonly property int gutterSpace: UserInterface.space(winW, winH, "gutter")
    readonly property int actionButtonSize: UserInterface.size(winW, winH, "titleLarge")
    readonly property int actionIconSize: UserInterface.size(winW, winH, "bodyMedium")
    readonly property int headerFontSize: UserInterface.size(winW, winH, "bodyLarge")
    readonly property int searchHeight: UserInterface.size(winW, winH, "headlineMedium")
    readonly property int labelFontSize: UserInterface.size(winW, winH, "bodyCompact")
    readonly property int subLabelFontSize: UserInterface.size(winW, winH, "labelMedium")
    readonly property int emptyIconSize: UserInterface.size(winW, winH, "titleLarge")
    readonly property bool hasItems: ClipboardService.items.length > 0
    readonly property bool showPinFilter: ClipboardService.hasPinnedItems

    spacing: bodyLayout.sectionSpace

    function focusInput(): void {
      if (ClipboardService.searchOpen)
        searchInput.forceActiveFocus();
    }

    RowLayout {
      id: headerRow
      Layout.fillWidth: true
      Layout.fillHeight: false
      Layout.preferredHeight: bodyLayout.actionButtonSize
      Layout.maximumHeight: bodyLayout.actionButtonSize
      Layout.topMargin: bodyLayout.layoutSpace
      Layout.leftMargin: bodyLayout.layoutSpace
      Layout.rightMargin: bodyLayout.layoutSpace
      spacing: Math.max(2, bodyLayout.gutterSpace)

      Text {
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignVCenter
        text: "Clipboard"
        elide: Text.ElideRight
        font.family: UserInterface.textFont
        font.pixelSize: bodyLayout.headerFontSize
        font.weight: Font.Bold
        color: Theme.text
      }

      RowLayout {
        visible: bodyLayout.hasItems
        Layout.alignment: Qt.AlignVCenter
        spacing: Math.max(2, bodyLayout.gutterSpace)

        InteractiveSurface {
          visible: bodyLayout.showPinFilter
          Layout.preferredHeight: bodyLayout.actionButtonSize
          implicitWidth: allLabel.implicitWidth + bodyLayout.sectionSpace * 3
          topLeftRadius: UserInterface.baseRadius
          bottomLeftRadius: UserInterface.baseRadius
          topRightRadius: UserInterface.innerRadius
          bottomRightRadius: UserInterface.innerRadius
          color: ClipboardService.filterMode === "all" ? Theme.primaryBackdrop : Theme.surfaceBackdrop
          hoverColor: ClipboardService.filterMode === "all" ? Qt.lighter(Theme.primary, 1.1) : Theme.subtleTint
          rippleColor: ClipboardService.filterMode === "all" ? Theme.background : Theme.primary
          pressedScale: 0.96
          onClicked: ClipboardService.filterMode = "all"

          Text {
            id: allLabel
            anchors.centerIn: parent
            text: "All"
            font.family: UserInterface.textFont
            font.pixelSize: bodyLayout.subLabelFontSize
            font.weight: ClipboardService.filterMode === "all" ? Font.Bold : Font.Medium
            color: ClipboardService.filterMode === "all" ? Theme.background : Theme.text
          }
        }

        InteractiveSurface {
          visible: bodyLayout.showPinFilter
          Layout.preferredHeight: bodyLayout.actionButtonSize
          implicitWidth: pinnedLabel.implicitWidth + bodyLayout.sectionSpace * 3
          radius: UserInterface.innerRadius
          color: ClipboardService.filterMode === "pinned" ? Theme.primaryBackdrop : Theme.surfaceBackdrop
          hoverColor: ClipboardService.filterMode === "pinned" ? Qt.lighter(Theme.primary, 1.1) : Theme.subtleTint
          rippleColor: ClipboardService.filterMode === "pinned" ? Theme.background : Theme.primary
          pressedScale: 0.96
          onClicked: ClipboardService.filterMode = "pinned"

          Text {
            id: pinnedLabel
            anchors.centerIn: parent
            text: "Pinned"
            font.family: UserInterface.textFont
            font.pixelSize: bodyLayout.subLabelFontSize
            font.weight: ClipboardService.filterMode === "pinned" ? Font.Bold : Font.Medium
            color: ClipboardService.filterMode === "pinned" ? Theme.background : Theme.text
          }
        }

        IconButton {
          Layout.preferredWidth: bodyLayout.actionButtonSize
          Layout.preferredHeight: bodyLayout.actionButtonSize
          winW: bodyLayout.winW
          winH: bodyLayout.winH
          icon: ClipboardService.searchOpen ? "close" : "search"
          buttonSize: bodyLayout.actionButtonSize
          iconSize: bodyLayout.actionIconSize
          topLeftRadius: bodyLayout.showPinFilter ? UserInterface.innerRadius : UserInterface.baseRadius
          bottomLeftRadius: bodyLayout.showPinFilter ? UserInterface.innerRadius : UserInterface.baseRadius
          topRightRadius: UserInterface.innerRadius
          bottomRightRadius: UserInterface.innerRadius
          active: ClipboardService.searchOpen
          activeColor: Theme.primaryBackdrop
          activeIconColor: Theme.background
          backgroundColor: Theme.surfaceBackdrop
          inactiveHoverColor: Theme.subtleTint
          onClicked: {
            if (ClipboardService.searchOpen) {
              ClipboardService.searchQuery = "";
              ClipboardService.searchOpen = false;
              searchInput.focus = false;
            } else {
              ClipboardService.searchOpen = true;
              Qt.callLater(() => searchInput.forceActiveFocus());
            }
          }

          Behavior on topLeftRadius {
            EffectAnimation {
              duration: Motion.durationShort
            }
          }

          Behavior on bottomLeftRadius {
            EffectAnimation {
              duration: Motion.durationShort
            }
          }
        }

        ConfirmActions {
          winW: bodyLayout.winW
          winH: bodyLayout.winH
          btnSize: bodyLayout.actionButtonSize
          iconPx: bodyLayout.actionIconSize
          confirmIconPx: bodyLayout.actionIconSize
          idleIcon: "delete_sweep"
          idleBackgroundColor: Theme.surfaceBackdrop
          idleHoverColor: Theme.subtleTint
          idleTopLeftRadius: UserInterface.innerRadius
          idleBottomLeftRadius: UserInterface.innerRadius
          onConfirmed: ClipboardService.clear()
        }
      }
    }

    ExpandableSection {
      expanded: ClipboardService.searchOpen
      targetHeight: bodyLayout.searchHeight
      Layout.leftMargin: bodyLayout.layoutSpace
      Layout.rightMargin: bodyLayout.layoutSpace

      Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: bodyLayout.searchHeight
        radius: UserInterface.baseRadius
        color: Theme.surfaceBackdrop

        RowLayout {
          anchors {
            fill: parent
            leftMargin: bodyLayout.sectionSpace
            rightMargin: bodyLayout.gutterSpace
          }
          spacing: bodyLayout.gutterSpace * 2

          Text {
            text: "search"
            font.family: UserInterface.iconFont
            font.pixelSize: bodyLayout.actionIconSize
            color: Theme.muted
          }

          TextInput {
            id: searchInput
            Layout.fillWidth: true
            color: Theme.text
            selectionColor: Theme.primary
            selectedTextColor: Theme.background
            font.family: UserInterface.textFont
            font.pixelSize: bodyLayout.labelFontSize
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            text: ClipboardService.searchQuery
            onTextEdited: ClipboardService.searchQuery = text
            Keys.onEscapePressed: {
              if (ClipboardService.searchQuery.length > 0) {
                ClipboardService.searchQuery = "";
              } else {
                ClipboardService.searchOpen = false;
                searchInput.focus = false;
              }
            }

            Text {
              anchors.fill: parent
              verticalAlignment: Text.AlignVCenter
              text: "Search clipboard..."
              color: Theme.muted
              font.family: UserInterface.textFont
              font.pixelSize: bodyLayout.labelFontSize
              visible: searchInput.text.length === 0
            }
          }

          IconButton {
            visible: opacity > 0.01
            opacity: ClipboardService.searchQuery.length > 0 ? 1.0 : 0.0
            winW: bodyLayout.winW
            winH: bodyLayout.winH
            icon: "close"
            buttonSize: bodyLayout.actionButtonSize
            iconSize: bodyLayout.actionIconSize
            backgroundColor: "transparent"
            inactiveHoverColor: Theme.subtleTint
            onClicked: ClipboardService.searchQuery = ""

            Behavior on opacity {
              EffectAnimation {
                duration: Motion.durationMicro
              }
            }
          }
        }
      }
    }

    Item {
      Layout.fillWidth: true
      Layout.fillHeight: true
      Layout.leftMargin: bodyLayout.layoutSpace
      Layout.rightMargin: bodyLayout.layoutSpace
      Layout.bottomMargin: bodyLayout.layoutSpace

      EmptyState {
        anchors.centerIn: parent
        width: parent.width
        visible: ClipboardService.filteredItems.length === 0
        winW: bodyLayout.winW
        winH: bodyLayout.winH
        icon: "content_paste_off"
        iconSize: bodyLayout.emptyIconSize
        title: ClipboardService.searchQuery.length > 0 ? "No matching clips" : "Clipboard history is empty"
        subtitle: ClipboardService.searchQuery.length > 0 ? "Try a different search term" : "Copy text to save it here"
        titleSize: bodyLayout.labelFontSize
        titleColor: Theme.muted
      }

      AnimatedListView {
        id: clipList
        anchors.fill: parent
        visible: ClipboardService.filteredItems.length > 0
        animationsEnabled: ClipboardService.isOpen
        spacing: bodyLayout.sectionSpace
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: ScriptModel {
          values: ClipboardService.filteredItems
          objectProp: "id"
        }

        SmoothScroll {
          view: clipList
        }

        delegate: InteractiveSurface {
          id: clipDelegate
          required property var modelData

          width: clipList.width
          implicitHeight: rowLayout.implicitHeight + bodyLayout.sectionSpace * 2
          radius: UserInterface.baseRadius
          color: Theme.surfaceBackdrop
          hoverColor: Theme.overlayBackdrop
          rippleColor: Theme.primary
          pressedScale: 0.99
          onClicked: ClipboardService.copyById(String(clipDelegate.modelData.id || ""), true)

          RowLayout {
            id: rowLayout
            anchors {
              fill: parent
              leftMargin: bodyLayout.sectionSpace
              rightMargin: bodyLayout.sectionSpace
              topMargin: bodyLayout.sectionSpace
              bottomMargin: bodyLayout.sectionSpace
            }
            spacing: bodyLayout.sectionSpace

            ColumnLayout {
              Layout.fillWidth: true
              spacing: bodyLayout.gutterSpace

              Text {
                Layout.fillWidth: true
                text: String(clipDelegate.modelData.preview || "")
                wrapMode: Text.WordWrap
                maximumLineCount: 2
                elide: Text.ElideRight
                font.family: UserInterface.textFont
                font.pixelSize: bodyLayout.labelFontSize
                font.weight: Font.Medium
                color: Theme.text
              }

              Text {
                Layout.fillWidth: true
                text: ClipboardService.formatEntryMeta(clipDelegate.modelData)
                elide: Text.ElideRight
                font.family: UserInterface.textFont
                font.pixelSize: bodyLayout.subLabelFontSize
                font.features: ({ "tnum": 1 })
                color: Theme.muted
              }
            }

            RowLayout {
              Layout.alignment: Qt.AlignVCenter
              spacing: Math.max(2, bodyLayout.gutterSpace)

              IconButton {
                winW: bodyLayout.winW
                winH: bodyLayout.winH
                icon: "push_pin"
                buttonSize: bodyLayout.actionButtonSize
                iconSize: bodyLayout.actionIconSize
                topLeftRadius: UserInterface.baseRadius
                bottomLeftRadius: UserInterface.baseRadius
                topRightRadius: UserInterface.innerRadius
                bottomRightRadius: UserInterface.innerRadius
                active: Boolean(clipDelegate.modelData.pinned)
                activeColor: Theme.primaryBackdrop
                activeIconColor: Theme.background
                backgroundColor: clipDelegate.hovered ? Theme.subtleTint : Theme.overlayBackdrop
                inactiveHoverColor: Theme.subtleTint
                onClicked: ClipboardService.togglePin(String(clipDelegate.modelData.id || ""))
              }

              IconButton {
                winW: bodyLayout.winW
                winH: bodyLayout.winH
                icon: "close"
                buttonSize: bodyLayout.actionButtonSize
                iconSize: bodyLayout.actionIconSize
                topLeftRadius: UserInterface.innerRadius
                bottomLeftRadius: UserInterface.innerRadius
                topRightRadius: UserInterface.baseRadius
                bottomRightRadius: UserInterface.baseRadius
                backgroundColor: clipDelegate.hovered ? Theme.subtleTint : Theme.overlayBackdrop
                inactiveHoverColor: Theme.errorBackdrop
                hoverIconColor: Theme.background
                onClicked: ClipboardService.remove(String(clipDelegate.modelData.id || ""))
              }
            }
          }
        }
      }
    }
  }
}
