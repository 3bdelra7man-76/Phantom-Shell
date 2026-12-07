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
    readonly property string percentage: Math.round(level * 100) + "%"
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

    // Dark wells keep the same foreground contrast as the moving fill passes
    // through either end. Neither changes position with the level.
    Rectangle {
        x: Theme.osdEndInset
        anchors.verticalCenter: parent.verticalCenter
        width: height
        height: parent.height - Theme.osdEndInset * 2
        radius: height / 2
        color: Theme.osdLabelSurface
        PlaybackIcon {
            id: glyphIcon
            anchors.centerIn: parent
            width: Theme.osdIconSize
            height: width
            icon: root.glyph
            color: Theme.textPrimary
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
    }
    TextMetrics {
        id: labelSpace
        font: label.font
        text: "100%"
    }
    Rectangle {
        anchors.right: parent.right
        anchors.rightMargin: Theme.osdEndInset
        anchors.verticalCenter: parent.verticalCenter
        width: Math.max(labelSpace.advanceWidth, label.implicitWidth) + Theme.osdLabelPadding * 2
        height: parent.height - Theme.osdEndInset * 2
        radius: height / 2
        color: Theme.osdLabelSurface
        SharedText {
            id: label
            anchors.fill: parent
            horizontalAlignment: Text.AlignHCenter
            font.pixelSize: Theme.osdFontSize
            font.weight: Font.Medium
            text: root.percentage
        }
    }
}
