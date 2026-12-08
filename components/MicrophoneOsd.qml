import QtQuick
import qs.core

Item {
    id: root

    required property bool muted
    readonly property string statusText: muted ? "Microphone muted" : "Microphone on"
    property real _glow: 0

    implicitWidth: Theme.osdMicrophoneWidth
    implicitHeight: Theme.osdTrackHeight
    Accessible.role: Accessible.Indicator
    Accessible.name: statusText

    function pulse(): void {
        glowPulse.restart();
    }

    SequentialAnimation {
        id: glowPulse
        NumberAnimation {
            target: root
            property: "_glow"
            to: 1
            duration: Theme.osdMicrophoneGlowRiseDuration
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: root
            property: "_glow"
            to: 0
            duration: Theme.osdMicrophoneGlowFallDuration
            easing.type: Easing.OutCubic
        }
    }

    TextMetrics {
        id: statusWidth
        font: label.font
        text: "Microphone muted"
    }

    Row {
        anchors.centerIn: parent
        spacing: Theme.osdMicrophoneGap

        Item {
            width: Theme.osdIconSize
            height: label.height

            HazeCloud {
                anchors.centerIn: parent
                width: parent.width + 2 * Theme.osdMicrophoneGlowExtent
                height: width
                color: Theme.osdMicrophoneGlow
                opacity: root._glow
                scale: 0.8 + 0.2 * root._glow
                visible: opacity > 0
            }
            PlaybackIcon {
                anchors.centerIn: parent
                width: parent.width
                height: width
                icon: "microphone"
                color: Theme.osdForeground
            }
            PlaybackIcon {
                anchors.centerIn: parent
                width: parent.width
                height: width
                icon: "microphone-slash"
                color: Theme.osdForeground
                opacity: root.muted ? 1 : 0
                scale: root.muted ? 1 : 0.7
                Behavior on opacity {
                    NumberAnimation {
                        duration: Theme.osdMicrophoneSlashDuration
                    }
                }
                Behavior on scale {
                    NumberAnimation {
                        duration: Theme.osdMicrophoneSlashDuration
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }

        SharedText {
            id: label
            width: Math.min(statusWidth.advanceWidth, Math.max(0, root.width - Theme.osdIconSize
                                                               - Theme.osdMicrophoneGap))
            height: root.height
            text: root.statusText
            font.pixelSize: Theme.osdFontSize
            font.weight: Font.DemiBold
            color: Theme.osdForeground
            elide: Text.ElideRight
        }
    }
}
