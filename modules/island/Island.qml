pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Window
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
    required property string screenName
    property string activePanel: ""
    property string _lastPanel: "music"
    property bool _calendarRequested: false
    readonly property string presentedPanel: activePanel || _lastPanel
    readonly property bool expanded: activePanel !== ""
    readonly property bool calendarOpen: activePanel === "calendar"
    readonly property bool calendarClosing: !expanded && _lastPanel === "calendar" && (reveal > 0 ||
                                                                                       !surfaceSettled)
    readonly property bool calendarPresentationActive: calendarOpen || calendarClosing
    readonly property bool musicOpen: activePanel === "music"
    property bool osdActive: false
    property string _osdKind: "volume"
    property real _osdLevel: 0
    property bool _osdMuted: false
    property Item _suspendedCalendarFocus: null
    property real osdReveal: osdActive ? 1 : 0
    property real osdShapeReveal: osdActive ? 1 : 0
    readonly property real panelOpacity: 1 - osdReveal
    // Preserve the tuned track and silhouette widths. The wider shoulder
    // uses some of the padding between the shoulder tip and the bar.
    readonly property real osdSideInset: Theme.notchShoulderWidth + Theme.osdHorizontalPadding
    readonly property bool microphoneOsd: _osdKind === "microphone"
    readonly property real osdContentWidth: microphoneOsd ? Theme.osdMicrophoneWidth :
                                                            Theme.osdTrackWidth
    readonly property alias calendarPresentation: calendarLoader.item
    readonly property alias notchSurface: notch
    readonly property alias musicPresentation: music
    readonly property alias panelBody: panelBounds
    readonly property alias widgetsSurface: widgets
    readonly property bool dragging: panel.dragging
    readonly property bool compactInputEnabled: SpotifyService.available && !musicOpen
                                                && musicReveal === 0
    readonly property bool panelInputEnabled: expanded && !osdActive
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
    readonly property real osdExpandedWidth: Math.max(collapsedWidth, Math.min(width,
                                                                               osdContentWidth + 2
                                                                               * osdSideInset))
    readonly property real osdExpandedHeight: Math.max(collapsedHeight, Theme.osdTrackHeight + 2
                                                       * Theme.osdVerticalPadding)
    // Scale both axes together from the top-edge centerline. The shared
    // control-point ratio then preserves the compact shoulder's sweep.
    readonly property real osdShoulderScale: osdExpandedHeight / collapsedHeight
    readonly property real shoulderScale: 1 + (osdShoulderScale - 1) * osdShapeReveal
    readonly property real frameOpeningWidth: Math.max(collapsedWidth, musicExpandedWidth,
                                                       calendarExpandedWidth, Math.min(width,
                                                                                       Math.max(Theme.osdTrackWidth,
                                                                                                Theme.osdMicrophoneWidth)
                                                                                       + 2 * osdSideInset))
    readonly property real canvasHeight: Math.max(musicExpandedHeight, calendarExpandedHeight,
                                                  osdExpandedHeight) + Theme.surfaceShadowExtent
    readonly property real expandedWidth: calendarOpen ? calendarExpandedWidth : musicExpandedWidth
    readonly property real expandedHeight: calendarOpen ? calendarExpandedHeight :
                                                          musicExpandedHeight
    readonly property real targetWidth: osdActive ? osdExpandedWidth : expanded ? expandedWidth :
                                                                                  collapsedWidth
    readonly property real targetHeight: osdActive ? osdExpandedHeight : expanded ? expandedHeight :
                                                                                    collapsedHeight
    property real surfaceWidth: targetWidth
    property real surfaceHeight: targetHeight
    readonly property bool surfaceSettled: Math.abs(surfaceWidth - targetWidth) < 0.1 && Math.abs(surfaceHeight
                                                                                                  - targetHeight)
                                           < 0.1
    readonly property bool calendarControlsReady: calendarOpen && !osdActive && surfaceSettled
                                                  && reveal === 1 && musicReveal === 0
                                                  && calendarLoader.status === Loader.Ready
    // Follow the live body edge so the pill keeps its clearance while the
    // OSD fades and the wider notch is still moving.
    readonly property real compactWidgetsX: notch.x + notch.width - notch.shoulder
                                            + Theme.notchWidgetsGap
    readonly property real expandedWidgetsX: Math.min(notch.x + notch.width + Theme.notchWidgetsGap,
                                                      width - widgets.implicitWidth
                                                      - Theme.screenFrameWidth)
    property real reveal: expanded && !osdActive ? 1 : 0
    property real musicReveal: musicOpen ? 1 : 0
    property real calendarReveal: calendarOpen ? 1 : 0
    implicitHeight: Math.max(notch.height + Theme.screenFrameWidth, widgets.y + widgets.height)

    onActivePanelChanged: {
        if (activePanel)
            _lastPanel = activePanel;
    }
    onCalendarOpenChanged: {
        // Keep Escape available while the planner loads. Closing moves QML
        // focus out of the editor and the window releases native focus.
        root.forceActiveFocus();
        if (!calendarOpen)
            return;
        _calendarRequested = true;
        const planner = calendarLoader.item as CalendarPanel;
        if (planner)
            planner.resetToToday();
    }
    onCalendarPresentationActiveChanged: {
        const planner = calendarLoader.item as CalendarPanel;
        if (!calendarPresentationActive && planner)
            planner.releaseEditors();
    }
    onCalendarControlsReadyChanged: {
        if (calendarControlsReady)
            Qt.callLater(focusCalendar);
    }
    function focusCalendar(): void {
        const planner = calendarLoader.item as CalendarPanel;
        if (!calendarControlsReady || !planner)
            return;
        const previous = _suspendedCalendarFocus;
        _suspendedCalendarFocus = null;
        if (previous && previous.visible && previous.enabled)
            previous.forceActiveFocus();
        else
            planner.forceActiveFocus();
    }
    function openMusic(): void {
        if (SpotifyService.available) {
            cancelOsd();
            activePanel = "music";
        }
    }
    function toggleCalendar(): void {
        cancelOsd();
        activePanel = activePanel === "calendar" ? "" : "calendar";
    }
    function closePanel(): void {
        cancelOsd();
        activePanel = "";
    }
    function cancelOsd(): void {
        osdTimeout.stop();
        _suspendedCalendarFocus = null;
        osdActive = false;
    }
    function showOsd(kind: string, level: real, muted: bool): void {
        if (!active || !Number.isFinite(level) || level < 0)
            return;
        if (!osdActive && calendarControlsReady)
            _suspendedCalendarFocus = root.Window.window?.activeFocusItem ?? null;
        _osdKind = kind;
        _osdLevel = level;
        _osdMuted = muted;
        osdActive = true;
        if (microphoneOsd)
            microphoneStatus.pulse();
        osdTimeout.restart();
    }
    function invalidateOsd(kind: string): void {
        if (osdActive && _osdKind === kind) {
            osdTimeout.stop();
            osdActive = false;
        }
    }
    Timer {
        id: osdTimeout
        interval: Config.osdTimeout
        onTriggered: root.osdActive = false
    }
    Connections {
        target: VolumeService
        function onLevelUpdated(level: real, muted: bool): void {
            root.showOsd("volume", level, muted);
        }
        function onLevelUnavailable(): void {
            root.invalidateOsd("volume");
        }
        function onMicrophoneMuteUpdated(muted: bool): void {
            root.showOsd("microphone", 0, muted);
        }
        function onMicrophoneUnavailable(): void {
            root.invalidateOsd("microphone");
        }
    }
    BrightnessMonitor {
        screenName: root.screenName
        onLevelUpdated: level => root.showOsd("brightness", level, false)
        onLevelUnavailable: root.invalidateOsd("brightness")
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
        enabled: root.calendarOpen && !root.osdActive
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
    Behavior on osdReveal {
        NumberAnimation {
            duration: Theme.osdFadeDuration
            easing.type: Easing.InOutCubic
        }
    }
    Behavior on osdShapeReveal {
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
        shoulderWidth: root.interpolate(Theme.notchShoulderWidth * root.shoulderScale,
                                        Theme.musicShoulderWidth)
        shoulderHeight: root.interpolate(topInset + (Theme.notchShoulderHeight - topInset)
                                         * root.shoulderScale, Theme.musicShoulderHeight)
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
                        active: root.active && root.musicOpen && !root.osdActive
                        opacity: root.musicReveal * root.panelOpacity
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
        opacity: root.panelOpacity
        visible: opacity > 0
    }

    Item {
        anchors.horizontalCenter: notch.horizontalCenter
        anchors.alignWhenCentered: false
        y: (Math.min(notch.height, root.osdExpandedHeight) - height) / 2
        width: Math.min(root.osdContentWidth, Math.max(0, root.surfaceWidth - 2
                                                       * root.osdSideInset))

        height: Theme.osdTrackHeight
        // Fade out before rounded shoulders and corners can cross the content.
        opacity: root.osdReveal * Math.max(0, Math.min(1, (width / root.osdContentWidth
                                                           - Theme.contentRevealStart) / (1
                                                                                          - Theme.contentRevealStart)))
        visible: root.osdReveal > 0

        LevelOsd {
            anchors.fill: parent
            visible: !root.microphoneOsd
            kind: root.microphoneOsd ? "volume" : root._osdKind
            level: root._osdLevel
            muted: root._osdMuted
        }
        MicrophoneOsd {
            id: microphoneStatus
            anchors.fill: parent
            visible: root.microphoneOsd
            muted: root.microphoneOsd && root._osdMuted
        }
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
        opacity: root.musicReveal * music.opacity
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
        opacity: {
            if (root.musicReveal === 0)
                return 1;
            // The expanded artwork is parked in its music slot during an OSD.
            // Wait for the notch to cover that slot again before revealing it.
            const covered = root.musicReveal === 1 ? root.contentOpacityFor(root.musicExpandedWidth,
                                                                            root.musicExpandedHeight) :
                                                     1;
            return Math.min(covered, root.panelOpacity);
        }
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
            opacity: root.presentedPanel === "music" ? root.panelOpacity * root.contentOpacityFor(
                                                           root.musicExpandedWidth,
                                                           root.musicExpandedHeight) : 0
            visible: opacity > 0
            enabled: root.musicOpen && !root.osdActive && root.reveal === 1 && root.musicReveal
                     === 1 && root.surfaceSettled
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
        opacity: {
            if (root.presentedPanel !== "calendar" || calendarLoader.status !== Loader.Ready)
                return 0;
            return root.panelOpacity * root.contentOpacityFor(root.calendarExpandedWidth,
                                                              root.calendarExpandedHeight);
        }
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
            if (!SpotifyService.available && root.musicOpen)
                root.activePanel = "";
        }
    }
}
