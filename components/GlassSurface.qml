import QtQuick
import qs.core

// Shared lighting is a tint over each face, not a blur/layer per tile or row.
Item {
    id: root

    property real radius: Theme.controlRadius
    property color fillColor: Theme.raisedSurface
    property color hoverColor: Qt.tint(fillColor, Theme.hoverTint)
    property color pressedColor: Qt.tint(fillColor, Theme.pressedTint)
    property bool hovered: false
    property bool pressed: false
    property bool selected: false
    property bool focused: false
    property bool raised: true
    // Behaviors need writable bound targets; no caller assigns these values.
    property real depth: raised ? (pressed ? Theme.surfacePressedDepth : Theme.surfaceDepth) : 0
    property color faceColor: {
        if (focused)
            return Theme.focusSurface;
        if (selected)
            return Qt.tint(fillColor, Theme.surfaceSelectionTint);
        if (pressed)
            return pressedColor;
        return hovered ? hoverColor : fillColor;
    }

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: Theme.contactShadow
        visible: root.raised
    }
    Rectangle {
        anchors.fill: parent
        anchors.bottomMargin: root.depth
        radius: root.radius
        gradient: Theme.surfaceRimLighting
        border.width: Theme.focusOutlineWidth
        border.color: root.focused ? Theme.focusOutline : root.selected ? Theme.accentForeground :
                                                                          "transparent"

        Rectangle {
            anchors.fill: parent
            anchors.margins: Theme.surfaceBorderWidth
            radius: Math.max(0, root.radius - Theme.surfaceBorderWidth)
            color: root.faceColor
            Rectangle {
                anchors.fill: parent
                radius: parent.radius
                gradient: Theme.surfaceFaceLighting
            }
        }
        Behavior on border.color {
            ColorAnimation {
                duration: Theme.hoverFeedbackDuration
            }
        }
    }
    Behavior on faceColor {
        ColorAnimation {
            duration: Theme.hoverFeedbackDuration
        }
    }
    Behavior on depth {
        NumberAnimation {
            duration: Theme.hoverFeedbackDuration
        }
    }
}
