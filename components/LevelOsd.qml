import QtQuick
import Quickshell.Widgets
import qs.core

Item {
    id: root

    required property string kind
    required property real level
    required property bool muted
    readonly property real fraction: Math.max(0, Math.min(1, level))
    property real _animatedFraction: fraction
    // Text shows the confirmed system level. Only the fill interpolates.
    readonly property string levelText: String(Math.round(level * 100))
    readonly property string percentage: levelText + "%"
    readonly property string glyph: {
        if (kind === "volume") {
            if (muted)
                return "volume-muted";
            if (level === 0)
                return "volume-zero";
        }
        const tier = level < Theme.osdLowThreshold ? "low" : level < Theme.osdHighThreshold
                                                     ? "medium" : "high";
        return kind + "-" + tier;
    }
    implicitWidth: Theme.osdTrackWidth
    implicitHeight: Theme.osdTrackHeight
    Accessible.role: Accessible.Indicator
    Accessible.name: (kind === "volume" ? (muted ? "Muted volume" : "Volume") : "Brightness") + " "
                     + percentage
    Behavior on _animatedFraction {
        NumberAnimation {
            duration: Theme.osdFillDuration
            easing.type: Easing.OutCubic
        }
    }

    ClippingRectangle {
        anchors.fill: parent
        radius: height / 2
        color: Theme.osdTrackSurface
        Rectangle {
            anchors.fill: parent
            gradient: Theme.surfaceFaceLighting
        }
        Rectangle {
            height: parent.height
            width: parent.width * root._animatedFraction
            radius: Math.min(width, height) / 2
            gradient: Theme.osdFillGradient
            opacity: root.muted ? Theme.osdMutedFillOpacity : 1
            Behavior on opacity {
                NumberAnimation {
                    duration: Theme.osdFadeDuration
                }
            }
        }
    }
    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: "transparent"
        border.width: Theme.surfaceBorderWidth
        border.color: Theme.surfaceHighlight
    }

    // The subdued fill carries contrast as it moves beneath the white glyphs.
    PlaybackIcon {
        id: glyphIcon
        x: Theme.osdEndInset
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.osdIconSize
        height: width
        icon: root.glyph
        color: Theme.osdForeground
        Behavior on icon {
            SequentialAnimation {
                NumberAnimation {
                    target: glyphIcon
                    property: "opacity"
                    to: Theme.osdIconTransitionOpacity
                    duration: Theme.osdIconFadeDuration
                }
                PropertyAction {}
                NumberAnimation {
                    target: glyphIcon
                    property: "opacity"
                    to: 1
                    duration: Theme.osdIconFadeDuration
                }
            }
        }
    }
    TextMetrics {
        id: numberSpace
        font: number.font
        text: "100"
    }
    SharedText {
        id: number
        anchors.right: percent.left
        anchors.rightMargin: Theme.osdPercentGap
        anchors.verticalCenter: parent.verticalCenter
        width: Math.max(numberSpace.advanceWidth, implicitWidth)
        height: parent.height
        horizontalAlignment: Text.AlignRight
        color: Theme.osdForeground
        font.pixelSize: Theme.osdFontSize
        font.weight: Font.Bold
        text: root.levelText
    }
    SharedText {
        id: percent
        anchors.right: parent.right
        anchors.rightMargin: Theme.osdEndInset
        anchors.baseline: number.baseline
        color: Theme.osdForeground
        font.pixelSize: Theme.osdPercentFontSize
        font.weight: Font.Normal
        text: "%"
    }
}
