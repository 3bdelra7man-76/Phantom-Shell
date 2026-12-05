pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell.Io
import Quickshell.Widgets
import qs.components
import qs.core
import qs.services
import qs.modules.calendar

Item {
    id: root

    required property bool active
    required property real screenHeight
    required property real screenPixelDensity
    property string activePanel: ""
    property string _lastPanel: "music"
    property bool _calendarRequested: false
    readonly property string presentedPanel: activePanel || _lastPanel
    readonly property bool expanded: activePanel !== ""
    readonly property bool calendarOpen: activePanel === "calendar"
    readonly property bool calendarKeyboardActive: calendarOpen || (activePanel === ""
                                                                    && _lastPanel === "calendar" && (
                                                                        reveal > 0 ||
                                                                        !surfaceSettled))
    readonly property bool musicOpen: activePanel === "music"
    readonly property alias calendarPresentation: calendarLoader.item
    readonly property alias notchSurface: notch
    readonly property alias musicPresentation: music
    readonly property alias panelBody: panelBounds
    readonly property alias widgetsSurface: widgets
    readonly property bool dragging: panel.dragging
    readonly property bool compactInputEnabled: SpotifyService.available && !musicOpen
                                                && musicReveal === 0
    readonly property bool panelInputEnabled: expanded
    readonly property real collapsedWidth: header.compactWidth + Theme.notchHorizontalPadding * 2
                                           + Theme.notchShoulderWidth * 2
    readonly property real collapsedHeight: Math.max(Theme.notchHeight, header.compactHeight
                                                     + Theme.notchVerticalPadding * 2)
    readonly property real musicExpandedWidth: Math.max(collapsedWidth, Math.min(width,
                                                                                 Theme.musicContentWidth
                                                                                 + (Theme.musicPadding
                                                                                    + Theme.musicShoulderWidth)
                                                                                 * 2))
    // The preferred width describes usable calendar body space; include both
    // shoulders when clamping the complete silhouette to its output.
    readonly property real calendarExpandedWidth: Math.max(collapsedWidth, Math.min(width
                                                                                    - Theme.calendarScreenMargin
                                                                                    * 2, Math.max(
                                                                                        Theme.calendarMinimumWidth,
                                                                                        width * Theme.calendarWidthRatio)
                                                                                    + Theme.musicShoulderWidth
                                                                                    * 2))
    readonly property real calendarBodyWidth: Math.max(0, calendarExpandedWidth
                                                       - Theme.musicShoulderWidth * 2)
    readonly property real musicExpandedHeight: collapsedHeight + Theme.musicTopGap
                                                + panel.implicitHeight + Theme.musicBottomPadding
    readonly property real calendarExpandedHeight: Math.max(collapsedHeight, Math.min(screenHeight
                                                                                      - Theme.calendarScreenMargin,
                                                                                      Math.max(Theme.calendarMinimumHeight,
                                                                                               screenHeight
                                                                                               * Theme.calendarHeightRatio)))
    readonly property real calendarPanelHeight: Math.max(0, calendarExpandedHeight
                                                         - collapsedHeight)
    readonly property real frameOpeningWidth: Math.max(collapsedWidth, musicExpandedWidth,
                                                       calendarExpandedWidth)
    readonly property real canvasHeight: Math.max(musicExpandedHeight, calendarExpandedHeight)
                                         + Theme.surfaceShadowExtent
    readonly property real expandedWidth: calendarOpen ? calendarExpandedWidth : musicExpandedWidth
    readonly property real expandedHeight: calendarOpen ? calendarExpandedHeight :
                                                          musicExpandedHeight
    readonly property real targetWidth: expanded ? expandedWidth : collapsedWidth
    readonly property real targetHeight: expanded ? expandedHeight : collapsedHeight
    property real surfaceWidth: targetWidth
    property real surfaceHeight: targetHeight
    readonly property bool surfaceSettled: Math.abs(surfaceWidth - targetWidth) < 0.1 && Math.abs(surfaceHeight
                                                                                                  - targetHeight)
                                           < 0.1
    readonly property bool calendarControlsReady: calendarOpen && surfaceSettled && reveal === 1
                                                  && musicReveal === 0 && calendarLoader.status
                                                  === Loader.Ready
    readonly property real compactWidgetsX: width / 2 + collapsedWidth / 2
                                            - Theme.notchShoulderWidth + Theme.notchWidgetsGap
    readonly property real expandedWidgetsX: Math.min(notch.x + notch.width + Theme.notchWidgetsGap,
                                                      width - widgets.implicitWidth
                                                      - Theme.screenFrameWidth)
    property real reveal: expanded ? 1 : 0
    property real musicReveal: musicOpen ? 1 : 0
    property real calendarReveal: calendarOpen ? 1 : 0
    implicitHeight: Math.max(notch.height + Theme.screenFrameWidth, widgets.y + widgets.height)

    onActivePanelChanged: {
        if (activePanel)
            _lastPanel = activePanel;
    }
    onCalendarOpenChanged: {
        if (calendarOpen)
            _calendarRequested = true;
        if (calendarOpen)
            root.forceActiveFocus();
        const planner = calendarLoader.item as CalendarPanel;
        if (planner && calendarOpen)
            planner.resetToToday();
        else if (activePanel === "")
            // End the editor's input-method session while the window still has
            // keyboard focus; the native focus lease ends after the animation.
            root.forceActiveFocus();
    }
    onCalendarKeyboardActiveChanged: {
        const planner = calendarLoader.item as CalendarPanel;
        if (!calendarKeyboardActive && planner)
            planner.releaseEditors();
    }
    onCalendarControlsReadyChanged: {
        if (calendarControlsReady)
            Qt.callLater(focusCalendar);
    }
    function focusCalendar(): void {
        const planner = calendarLoader.item as CalendarPanel;
        if (calendarControlsReady && planner)
            planner.forceActiveFocus();
    }
    function openMusic(): void {
        if (SpotifyService.available)
            activePanel = "music";
    }
    function toggleCalendar(): void {
        activePanel = activePanel === "calendar" ? "" : "calendar";
    }
    function closePanel(): void {
        activePanel = "";
    }
    function musicInterpolate(from: real, to: real): real {
        return from + (to - from) * musicReveal;
    }
    function interpolate(from: real, to: real): real {
        return from + (to - from) * reveal;
    }
    function contentOpacityFor(panelWidth: real, panelHeight: real): real {
        const distance = Math.max(Math.abs(surfaceWidth - panelWidth) / Math.max(1, panelWidth
                                                                                 - collapsedWidth),
                                  Math.abs(surfaceHeight - panelHeight) / Math.max(1, panelHeight
                                                                                   - collapsedHeight));
        return Math.max(0, Math.min(1, (1 - distance - Theme.contentRevealStart) / (1
                                                                                    - Theme.contentRevealStart)));
    }
    IpcHandler {
        target: "calendar"
        function toggle(): void {
            root.toggleCalendar();
        }
    }
    // Keep Escape live during opening too, before the planner's controls are
    // enabled. The window shortcut precedes ordinary editor key handling.
    Shortcut {
        sequence: "Escape"
        context: Qt.WindowShortcut
        autoRepeat: false
        enabled: root.calendarOpen
        onActivated: root.closePanel()
    }
    Keys.onEscapePressed: event => {
        if (root.calendarOpen) {
            if (!event.isAutoRepeat)
                root.closePanel();
            event.accepted = true;
        }
    }
    // Animate local geometry only. Retargeting a Behavior reverses from the
    // current value, including a calendar/music switch halfway through opening.
    Behavior on surfaceWidth {
        NumberAnimation {
            duration: Theme.transitionDuration
            easing.type: Easing.InOutCubic
        }
    }
    Behavior on surfaceHeight {
        NumberAnimation {
            duration: Theme.transitionDuration
            easing.type: Easing.InOutCubic
        }
    }
    Behavior on reveal {
        NumberAnimation {
            duration: Theme.transitionDuration
            easing.type: Easing.InOutCubic
        }
    }
    Behavior on musicReveal {
        NumberAnimation {
            duration: Theme.transitionDuration
            easing.type: Easing.InOutCubic
        }
    }
    Behavior on calendarReveal {
        NumberAnimation {
            duration: Theme.transitionDuration
            easing.type: Easing.InOutCubic
        }
    }

    RectangularShadow {
        x: panelBounds.x
        y: 0
        width: panelBounds.width
        height: panelBounds.height
        radius: notch.bottomRadius
        blur: Theme.surfaceShadowBlur
        color: Theme.panelShadow
    }

    Notch {
        id: notch
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.alignWhenCentered: false
        width: root.surfaceWidth
        height: root.surfaceHeight
        shoulderWidth: root.interpolate(Theme.notchShoulderWidth, Theme.musicShoulderWidth)
        shoulderHeight: root.interpolate(Theme.notchShoulderHeight, Theme.musicShoulderHeight)
        shoulderCurve: root.interpolate(Theme.notchShoulderCurve, Theme.musicShoulderCurve)
        outlineSpan: root.frameOpeningWidth
        backgroundActive: true
        background: Component {
            HazeBackdrop {
                calendarAmount: root.presentedPanel === "calendar" ? root.reveal : 0
                Loader {
                    anchors.fill: parent
                    active: root.presentedPanel === "music" && (root.musicOpen || root.musicReveal
                                                                > 0)
                    sourceComponent: MusicBackdrop {
                        artworkSource: SpotifyService.artworkSource
                        playing: SpotifyService.playing
                        trackTitle: SpotifyService.title
                        headerHeight: root.collapsedHeight
                        shoulderWidth: notch.shoulder
                        active: root.active && root.musicOpen
                        opacity: root.musicReveal
                    }
                }
            }
        }
    }

    DateTimeHeader {
        id: header
        calendarExpansion: root.calendarReveal
        logicalPixelDensity: root.screenPixelDensity
        anchors.horizontalCenter: notch.horizontalCenter
        anchors.alignWhenCentered: false
        y: (root.collapsedHeight - height) / 2
    }

    WidgetsPill {
        id: widgets
        x: root.interpolate(root.compactWidgetsX, root.expandedWidgetsX)
        y: Config.widgetsTopInset

        Item {
            id: spotifySlot
            implicitWidth: SpotifyService.available ? Theme.artworkDiameter * (1
                                                                               - root.musicReveal) :
                                                      0
            implicitHeight: Theme.artworkDiameter
            visible: SpotifyService.available && implicitWidth > 0
        }
    }

    RectangularShadow {
        anchors.fill: music
        radius: music.width / 2
        blur: Theme.artworkGlowBlur
        spread: Theme.artworkGlowSpread
        color: Qt.alpha(Theme.orchidGlow, Theme.artworkGlowOpacity)
        opacity: root.musicReveal
        visible: music.visible && opacity > 0
    }

    SpotifyWidget {
        id: music
        readonly property real compactX: widgets.x + Theme.widgetsHorizontalPadding
        readonly property real expandedX: root.width / 2 - root.musicExpandedWidth / 2
                                          + Theme.musicShoulderWidth + Theme.musicPadding
        readonly property real compactY: Config.widgetsTopInset + Theme.widgetsVerticalPadding
        readonly property real expandedY: root.collapsedHeight + Theme.musicTopGap
        x: root.musicInterpolate(compactX, expandedX)
        y: root.musicInterpolate(compactY, expandedY)
        width: root.musicInterpolate(Theme.artworkDiameter, Theme.musicArtworkDiameter)
        height: width
        visible: SpotifyService.available
        artworkSource: SpotifyService.artworkSource
        progress: SpotifyService.progress
        paused: SpotifyService.paused
        ringWidth: root.musicInterpolate(Theme.progressWidth, Theme.musicProgressWidth)
        artworkGap: root.musicInterpolate(Theme.artworkRingGap, Theme.musicArtworkRingGap)

        MouseArea {
            anchors.fill: parent
            enabled: root.compactInputEnabled
            cursorShape: Qt.PointingHandCursor
            onClicked: root.openMusic()
        }
    }

    Item {
        id: panelClip
        x: notch.x + notch.shoulder
        y: root.collapsedHeight
        width: Math.max(0, notch.width - notch.shoulder * 2)
        height: Math.max(0, notch.height - y - Theme.musicBottomPadding)
        clip: true

        ExpandedMusicPanel {
            id: panel
            x: Theme.musicPadding
            y: Theme.musicTopGap
            width: Math.max(0, root.musicExpandedWidth - (Theme.musicShoulderWidth
                                                          + Theme.musicPadding) * 2)
            // Reveal controls during the final part of geometry, without a second
            // sequential fade that delays the useful end of an otherwise fast open.
            opacity: root.presentedPanel === "music" ? root.contentOpacityFor(
                                                           root.musicExpandedWidth,
                                                           root.musicExpandedHeight) : 0
            visible: opacity > 0
            enabled: root.activePanel === "music" && root.reveal === 1 && root.musicReveal === 1
                     && root.surfaceSettled
            Behavior on opacity {
                enabled: root.reveal === 1
                NumberAnimation {
                    duration: Theme.panelSwitchFadeDuration
                }
            }
            title: SpotifyService.title
            artist: SpotifyService.artist
            playing: SpotifyService.playing
            position: SpotifyService.position
            duration: SpotifyService.duration
            trackKey: SpotifyService.trackKey
            canPrevious: SpotifyService.canPrevious
            canNext: SpotifyService.canNext
            canTogglePlayback: SpotifyService.canTogglePlayback
            canSeek: SpotifyService.canSeek
            onPreviousRequested: SpotifyService.previous()
            onNextRequested: SpotifyService.next()
            onToggleRequested: SpotifyService.togglePlayback()
            onSeekRequested: seconds => SpotifyService.seekTo(seconds)
        }
    }

    ClippingRectangle {
        id: calendarClip
        // Keep the open contour's entire stroke above the clipped content.
        // The inset radii share the notch's corner centers at any scale.
        readonly property real outlineInset: Theme.screenFrameWidth / 2
        x: notch.x + notch.shoulder + outlineInset
        y: root.collapsedHeight
        width: Math.max(0, notch.width - notch.shoulder * 2 - outlineInset * 2)
        height: Math.max(0, notch.height - y - outlineInset)
        color: "transparent"
        topLeftRadius: 0
        topRightRadius: 0
        bottomLeftRadius: Math.max(0, notch.bottomRadius - outlineInset)
        bottomRightRadius: bottomLeftRadius
        opacity: root.presentedPanel === "calendar" && calendarLoader.status === Loader.Ready
                 ? root.contentOpacityFor(root.calendarExpandedWidth, root.calendarExpandedHeight) :
                   0
        visible: opacity > 0
        Behavior on opacity {
            enabled: root.reveal === 1
            NumberAnimation {
                duration: Theme.panelSwitchFadeDuration
            }
        }
        Loader {
            id: calendarLoader
            // Keep the planner layout fixed while the surface grows around it.
            x: (parent.width - width) / 2
            y: (1 - calendarClip.opacity) * Theme.contentLift
            width: root.calendarBodyWidth
            height: root.calendarPanelHeight
            asynchronous: true
            active: root._calendarRequested
            enabled: root.calendarControlsReady
            sourceComponent: CalendarPanel {
                store: CalendarStore
                viewportWidth: Math.min(root.calendarBodyWidth, calendarClip.width)
                onDismissRequested: root.closePanel()
            }
            onLoaded: {
                const planner = item as CalendarPanel;
                if (root.calendarOpen)
                    planner.resetToToday();
                else
                    planner.releaseEditors();
                Qt.callLater(root.focusCalendar);
            }
        }
    }

    // The window's bounded input region follows only the solid panel body.
    Item {
        id: panelBounds
        x: notch.x + notch.shoulder
        width: Math.max(0, notch.width - notch.shoulder * 2)
        height: notch.height
    }

    // Both compact and expanded presentations share this one refresh owner.
    Timer {
        interval: Config.progressRefreshInterval
        running: root.active && music.visible && SpotifyService.playing
                 && SpotifyService.progressSupported
        repeat: true
        triggeredOnStart: true
        onTriggered: SpotifyService.refreshPosition()
    }

    Connections {
        target: SpotifyService
        function onAvailableChanged(): void {
            if (!SpotifyService.available && root.activePanel === "music")
                root.closePanel();
        }
    }
}
