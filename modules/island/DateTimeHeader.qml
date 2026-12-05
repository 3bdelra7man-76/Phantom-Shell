import QtQuick
import Quickshell
import qs.components
import qs.core

Row {
    id: root

    property real calendarExpansion: 0
    readonly property real fontScale: 1 + Theme.calendarHeaderFontIncrease * calendarExpansion
    required property real logicalPixelDensity
    // QML font.pointSize is real-valued. Convert the tuned logical-pixel sizes
    // with this window's screen DPI (72 points/inch, 25.4 millimeters/inch).
    readonly property real pointsPerPixel: logicalPixelDensity > 0 ? 72 / (logicalPixelDensity
                                                                           * 25.4) : 72 / 96
    // Compact metrics stay independent of the animated typography; otherwise
    // closing would keep retargeting the notch's width as the font shrinks.
    readonly property real compactWidth: dateSize.advanceWidth + Theme.dateTimeGap
                                         + timeSize.advanceWidth
    readonly property real compactHeight: Math.max(dateMetrics.height, timeMetrics.height)
    spacing: Theme.dateTimeGap + (Theme.calendarDateTimeGap - Theme.dateTimeGap) * calendarExpansion

    function scaledFont(pixelSize: real, weight: int): var {
        const result = Qt.font({
                                   family: Theme.effectiveFontFamily,
                                   weight: weight,
                                   features: {
                                       "tnum": 1
                                   }
                               });
        // Set a real point size on the new font value: Qt.font({...}) rounds
        // fractional pointSize fields on this runtime. No live binding is changed.
        result.pointSize = pixelSize * pointsPerPixel * fontScale;
        return result;
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
    FontMetrics {
        id: dateMetrics
        font.family: Theme.effectiveFontFamily
        font.pixelSize: Theme.dateFontSize
        font.features: ({
                            "tnum": 1
                        })
    }
    TextMetrics {
        id: dateSize
        font: dateMetrics.font
        text: date.text
    }
    FontMetrics {
        id: timeMetrics
        font.family: Theme.effectiveFontFamily
        font.pixelSize: Theme.timeFontSize
        font.weight: Font.Medium
        font.features: ({
                            "tnum": 1
                        })
    }
    TextMetrics {
        id: timeSize
        font: timeMetrics.font
        text: time.text
    }

    SharedText {
        id: date
        text: Qt.formatDateTime(clock.date, Config.dateFormat)
        color: Theme.textSecondary
        // Fractional point sizes interpolate real font metrics, without a scale
        // transform or integer pixel-size steps. The screen supplies the unit conversion.
        font: root.scaledFont(Theme.dateFontSize, Font.Normal)
        anchors.verticalCenter: parent.verticalCenter
    }
    SharedText {
        id: time
        text: Qt.formatDateTime(clock.date, Config.timeFormat)
        color: Theme.clockForeground
        font: root.scaledFont(Theme.timeFontSize, Font.Medium)
        anchors.verticalCenter: parent.verticalCenter
    }
}
