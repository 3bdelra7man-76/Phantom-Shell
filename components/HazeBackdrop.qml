import QtQuick
import qs.core

Item {
    id: root
    property real calendarAmount: 0

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop {
                position: 0
                color: Theme.panelBackground
            }
            GradientStop {
                position: 1
                color: Qt.alpha(Theme.deepBackground, Theme.panelLowerOpacity)
            }
        }
    }
    HazeCloud {
        x: -width * 0.10
        y: parent.height * 0.30 - height / 2
        width: parent.width * 0.95
        height: width
        color: Qt.alpha(Theme.deepViolet, Theme.compactLight + root.calendarAmount
                        * Theme.calendarVioletLight)
    }
    HazeCloud {
        x: parent.width * 0.46
        y: parent.height * 0.85 - height / 2
        width: parent.width * 0.65
        height: width
        color: Qt.alpha(Theme.orchidGlow, root.calendarAmount * Theme.calendarOrchidLight)
    }
    HazeCloud {
        x: parent.width * 0.08
        y: parent.height * 0.95 - height / 2
        width: parent.width * 0.65
        height: width
        color: Qt.alpha(Theme.accentForeground, Theme.compactLight + root.calendarAmount
                        * Theme.calendarLavenderLight)
    }
    HazeCloud {
        x: parent.width * 0.76
        y: parent.height * 0.25 - height / 2
        width: parent.width * 0.40
        height: width
        color: Qt.alpha(Theme.icyHighlight, root.calendarAmount * Theme.calendarBlueLight)
    }
    // Broad lower shading and a quiet header; no animated lighting at rest.
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop {
                position: 0
                color: Theme.headerShade
            }
            GradientStop {
                position: Theme.headerQuietEnd
                color: "transparent"
            }
            GradientStop {
                position: Theme.lowerShadeStart
                color: "transparent"
            }
            GradientStop {
                position: 1
                color: Theme.lowerShade
            }
        }
    }
    Rectangle {
        width: parent.width
        height: Theme.surfaceBorderWidth
        color: Theme.surfaceHighlight
    }
}
