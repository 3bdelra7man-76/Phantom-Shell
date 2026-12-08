pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root
    // Violet Haze: semantic roles keep material and interaction colors shared.
    property color deepBackground: "#080B12"
    property color inkSurface: "#171127"
    property color deepViolet: "#372064"
    property color accentPrimary: "#9665E8"
    property color accentForeground: "#C0A5EF"
    property color orchidGlow: "#B65AA6"
    property color icyHighlight: "#A9CCF5"
    property color warmHighlight: "#E9D7AE"
    property color textPrimary: "#F2EDF9"
    property color textSecondary: "#B8AFC9"
    property color accentSecondary: accentForeground
    property color accentMuted: deepViolet
    property color surfaceBackground: deepBackground
    property color clockForeground: accentForeground
    property real panelOpacity: 0.94
    property real panelLowerOpacity: 0.97
    property color panelBackground: Qt.alpha(inkSurface, panelOpacity)
    property color raisedSurface: Qt.tint(inkSurface, Qt.alpha(accentForeground, 0.025))
    property color denseSurface: Qt.tint(deepBackground, Qt.alpha(inkSurface, 0.80))
    property color surfaceEdge: Qt.alpha(accentForeground, 0.16)
    property color surfaceHighlight: Qt.alpha(accentForeground, 0.22)
    property color surfaceLowEdge: Qt.alpha(deepBackground, 0.85)
    property color surfaceTopTint: Qt.alpha(accentForeground, 0.045)
    property color surfaceBottomTint: Qt.alpha(deepBackground, 0.32)
    property color pressedTint: Qt.alpha(accentPrimary, 0.10)
    property color hoverTint: Qt.alpha(accentForeground, 0.05)
    property color surfaceSelectionTint: Qt.alpha(accentPrimary, 0.16)
    property real surfaceFaceMidpoint: 0.45
    property real lightFalloffPosition: 0.45
    property real lightFalloffOpacity: 0.45
    property real headerQuietEnd: 0.30
    property real lowerShadeStart: 0.75
    property color headerShade: Qt.alpha(deepBackground, 0.22)
    property color lowerShade: Qt.alpha(deepBackground, 0.24)
    property color paneSurface: Qt.alpha(denseSurface, 0.64)
    property real paneBleed: 6
    property real scrollBarWidth: 6
    property real scrollBarPadding: 2
    property real scrollBarGutter: scrollBarWidth + scrollBarPadding * 2
    property color scrollBarIdle: Qt.alpha(accentForeground, 0.28)
    property color scrollBarActive: Qt.alpha(accentForeground, 0.60)
    property color contactShadow: Qt.alpha(deepBackground, 0.65)
    property color panelShadow: Qt.alpha(deepBackground, 0.55)
    // Shared gradients avoid allocating stops/brushes for every date and row.
    readonly property Gradient surfaceRimLighting: Gradient {
        GradientStop {
            position: 0
            color: root.surfaceHighlight
        }
        GradientStop {
            position: root.surfaceFaceMidpoint
            color: root.surfaceEdge
        }
        GradientStop {
            position: 1
            color: root.surfaceLowEdge
        }
    }
    readonly property Gradient surfaceFaceLighting: Gradient {
        GradientStop {
            position: 0
            color: root.surfaceTopTint
        }
        GradientStop {
            position: root.surfaceFaceMidpoint
            color: "transparent"
        }
        GradientStop {
            position: 1
            color: root.surfaceBottomTint
        }
    }
    property real surfaceBorderWidth: 1
    property real surfaceDepth: 1.5
    property real surfacePressedDepth: 0.4
    property real surfaceShadowBlur: 10
    property real surfaceShadowExtent: 12
    property real calendarVioletLight: 0.23
    property real calendarLavenderLight: 0.09
    property real calendarOrchidLight: 0.10
    property real calendarBlueLight: 0.035
    property real compactLight: 0.065
    property real contentLift: 4
    property color tooltipSurface: Qt.tint(inkSurface, Qt.alpha(deepBackground, 0.35))
    property color progressAccent: accentPrimary
    property color progressTrack: accentMuted
    property color artworkFallback: inkSurface
    property color artworkGlyph: accentSecondary
    property color artworkShade: "#000000"
    property color pauseIcon: "#FFFFFF"
    property color focusOutline: Qt.alpha(accentForeground, 0.80)
    property color focusSurface: Qt.tint(denseSurface, Qt.alpha(accentPrimary, 0.10))
    property color selectionSurface: Qt.alpha(accentPrimary, 0.32)
    property real focusOutlineWidth: 1
    property color buttonBackground: raisedSurface
    property color buttonHover: Qt.tint(raisedSurface, Qt.alpha(accentForeground, 0.08))
    property color buttonPressed: Qt.tint(raisedSurface, Qt.alpha(accentPrimary, 0.13))

    property string fontFamily: "Sharphy"
    property string fallbackFontFamily: "Noto Sans"
    // Optional project-relative font URL; keep licensed font files in the project.
    property url fontSource: ""
    readonly property string installedFontFamily: {
        const preferred = fontFamily.toLowerCase();
        return Qt.fontFamilies().find(name => name.toLowerCase() === preferred) || "";
    }
    readonly property string effectiveFontFamily: {
        if (bundledFont.status === FontLoader.Ready)
            return bundledFont.name;
        return installedFontFamily || fallbackFontFamily;
    }
    FontLoader {
        id: bundledFont
        source: root.fontSource
    }
    property int timeFontSize: 14
    property int dateFontSize: 12
    property int fallbackFontSize: 16
    property int titleFontSize: 16
    property int artistFontSize: 12
    property int timelineFontSize: 11
    property int buttonFontSize: 12

    // Reduce the old 44px height once: one pixel above and below the header.
    property real notchHeight: 42
    property real notchHorizontalPadding: 22
    property real notchVerticalPadding: 6
    property real notchBottomRadius: 30
    property real notchShoulderWidth: 30
    property real notchShoulderHeight: 20
    property real notchShoulderCurve: 0.55
    property real musicShoulderWidth: 76
    property real musicShoulderHeight: 50
    property real musicShoulderCurve: 0.62
    // Measured from the compact body, not the outer top shoulder tip.
    property real notchWidgetsGap: 16
    property real screenFrameWidth: 2.0
    property real screenFrameOpacity: 0.20
    property color screenFrameColor: clockForeground

    // Generic pill defaults are independent of the compact widgets pill.
    property real pillHeight: 42
    property real pillPadding: 12
    property real pillVerticalPadding: 2
    property real widgetsPillHeight: 36
    property real widgetsHorizontalPadding: 4
    property real widgetsVerticalPadding: 4
    property real dateTimeGap: 12
    property real widgetGap: 8
    property real artworkDiameter: 30
    property int artworkDecodedSize: 96
    property real progressWidth: 1.95
    property real artworkRingGap: 1.5
    property real pausedOverlayOpacity: 0.30
    property real pauseBarWidth: 2
    property real pauseBarHeight: 10
    property real pauseBarGap: 3
    property int artworkFadeDuration: 120
    property int pauseFadeDuration: 120

    property real musicContentWidth: 360
    property real musicPadding: 20
    property real musicTopGap: 10
    property real musicBottomPadding: 16
    property real musicArtworkDiameter: 72
    property int musicArtworkDecodedSize: 216
    property real musicMetadataGap: 16
    property real musicSectionGap: 12
    property real musicProgressWidth: 2
    property real musicArtworkRingGap: 2
    property real controlHeight: 32
    property real controlMinimumWidth: 60
    property real controlPadding: 12
    property real controlGap: 8
    property real controlRadius: 10
    property real controlIconSize: 20
    property real controlIconButtonSize: 38
    property real controlGlyphIdleOpacity: 0.85
    property real controlGlyphPressedOpacity: 0.60
    property real disabledOpacity: 0.35
    property real timelineHeight: 42
    property real timelineHitHeight: 20
    property real timelineTrackHeight: 3
    property real timelineThumbDiameter: 10
    property int transitionDuration: 240
    property real osdTrackWidth: 254
    property real osdTrackHeight: 28
    property real osdHorizontalPadding: 25
    property real osdVerticalPadding: 10
    property real osdEndInset: 15
    property real osdIconSize: 16
    property int osdFontSize: 14
    property int osdPercentFontSize: Math.round(osdFontSize * 0.72)
    property real osdPercentGap: 2
    property real osdLowThreshold: 0.34
    property real osdHighThreshold: 0.67
    property int osdFadeDuration: 120
    property int osdFillDuration: 105
    property int osdIconFadeDuration: 65
    property real osdIconTransitionOpacity: 0.90
    property real osdMutedFillOpacity: 0.42
    property real osdMicrophoneWidth: 172
    property real osdMicrophoneGap: 9
    property int osdMicrophoneSlashDuration: 150
    property int osdMicrophoneGlowRiseDuration: 90
    property int osdMicrophoneGlowFallDuration: 210
    property real osdMicrophoneGlowExtent: 7
    property color osdMicrophoneGlow: Qt.alpha(accentForeground, 0.27)
    property color osdForeground: "#FFFFFF"
    property color osdTrackSurface: Qt.tint(inkSurface, Qt.alpha(deepBackground, 0.30))
    property color osdFillAccent: Qt.tint(accentPrimary, Qt.alpha(deepViolet, 0.37))
    property color osdFillHighlight: Qt.tint(accentForeground, Qt.alpha(deepViolet, 0.55))
    readonly property Gradient osdFillGradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop {
            position: 0
            color: root.deepViolet
        }
        GradientStop {
            position: 0.74
            color: root.osdFillAccent
        }
        GradientStop {
            position: 1
            color: root.osdFillHighlight
        }
    }
    property real contentRevealStart: 0.65
    property int hoverFeedbackDuration: 90
    property real backgroundArtworkOpacity: 0.40
    property int backgroundDecodedSize: 1024
    property real backgroundScrimOpacity: 0.12
    property real headerShadowOpacity: 0.85
    property real headerShadowExtraHeight: 8
    property real graphOpacity: 0.20
    property color graphColor: accentPrimary
    property int graphBarCount: 32
    property real graphHeight: 54
    property real graphBarGap: 3
    property int graphUpdateInterval: 80
    property real artworkGlowOpacity: 0.18
    property real artworkGlowBlur: 12
    property real artworkGlowSpread: 1

    // New feature settings; existing tuned geometry and timing stay independent.
    property real screenFrameInnerRadius: 18
    // Calendar settings are independent of the tuned music/notch values.
    property real calendarWidthRatio: 0.75
    property real calendarHeightRatio: 0.50
    property real calendarMinimumWidth: 860
    property real calendarMinimumHeight: 420
    property real calendarScreenMargin: 24
    property real calendarPadding: 20
    property real calendarGap: 12
    property real calendarHeaderHeight: 44
    property real calendarFeedbackHeight: 24
    property real calendarStackBreakpoint: 880
    property real calendarGridMinimumHeight: 300
    property real calendarAgendaMinimumHeight: 250
    property real calendarGridFraction: 0.62
    property real calendarWeekdayHeight: 24
    property real calendarAgendaHeaderHeight: calendarWeekdayHeight
    property real calendarAgendaBottomPadding: 12
    property real calendarGoalInputGap: 8
    property real calendarCellPadding: 4
    property real calendarDayNumberHeight: 18
    property int calendarDayNumberFontSize: timelineFontSize
    property real calendarDayHeaderHeight: calendarDayNumberHeight + calendarCellPadding * 2
    property real calendarBandHeight: 12
    property int calendarBandFontSize: 10
    property real calendarBandGap: 3
    property real calendarBandRadius: 4
    property real calendarBandOpacity: 0.40
    property int calendarMaxBands: 3
    property real calendarDateDiameter: 22
    property real calendarColorDotSize: 10
    property real calendarTaskHeight: 40
    property real calendarGoalHeaderHeight: 62
    property real calendarTaskAddHeight: 50
    property real calendarActionSize: 30
    property real calendarRowPadding: 10
    property real calendarSurfaceRadius: 12
    property real calendarHeaderActionWidth: 112
    property real calendarHeaderActionPadding: 14
    property real calendarNavigationGap: 6
    property real calendarDateOutlineWidth: 1.5
    property int calendarTitleFontSize: 20
    property int calendarFontSize: 13
    property real calendarTooltipWidth: 440
    property int calendarTransitionDuration: 160
    property color calendarSurface: denseSurface
    property color calendarText: textPrimary
    property color calendarMutedText: textSecondary
    property color calendarSeparator: Qt.alpha(accentForeground, 0.10)
    property color calendarHoverTint: hoverTint
    property color calendarSelectedTint: surfaceSelectionTint
    property color calendarTileSurface: Qt.alpha(raisedSurface, 0.91)
    property real calendarTileGap: 4
    property real calendarTileRadius: 8
    property real calendarMinimumTileHeight: 54
    property real calendarBandInset: 4
    property real calendarBandBottomInset: 2
    property color calendarTodayTint: Qt.alpha(accentForeground, 0.045)
    property color calendarTodayBorder: Qt.alpha(accentForeground, 0.50)
    property real calendarTodayOutlineWidth: 1
    property real calendarHeaderFontIncrease: 0.18
    property real calendarDateTimeGap: 16
    property real taskCheckboxDiameter: 18
    property real taskCheckboxStroke: 1.2
    property color taskCheckboxOutline: Qt.alpha(accentForeground, 0.50)
    property real taskCheckmarkSize: 12
    property color taskCheckmarkColor: deepBackground
    property int taskCheckboxDuration: 150
    property real taskCheckmarkInitialScale: 0.75
    // Defaults only: saved goal colors are never rewritten by a theme change.
    property list<string> calendarGoalColors: [accentPrimary, orchidGlow, icyHighlight, "#80B8AA",
        warmHighlight, accentForeground]
    property real inputHeight: 36
    property real inputPadding: 10
    property real inputRadius: 8
    property int inputFontSize: 13
    property int panelSwitchFadeDuration: 90
    property int tooltipDelay: 500
    property real tooltipGap: 4
    property color screenFrameFill: surfaceBackground
}
