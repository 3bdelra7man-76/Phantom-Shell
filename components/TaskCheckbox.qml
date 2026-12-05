import QtQuick
import qs.core

// The model owns completion; only the circle's presentation animates.
TextButton {
    id: root

    required property bool completed
    property real _reveal: completed ? 1 : 0
    property bool _ready: false
    implicitWidth: Theme.calendarActionSize
    implicitHeight: implicitWidth
    focusPolicy: Qt.TabFocus
    text: completed ? "Reopen task" : "Complete task"
    Accessible.name: text
    Accessible.role: Accessible.CheckBox
    Accessible.checkable: true
    Accessible.checked: completed
    background: Item {}
    Component.onCompleted: _ready = true

    contentItem: Item {
        Rectangle {
            anchors.centerIn: parent
            width: Theme.taskCheckboxDiameter
            height: width
            radius: width / 2
            color: "transparent"
            border.width: Theme.taskCheckboxStroke
            border.color: root.visualFocus ? Theme.focusOutline : root.hovered
                                             ? Theme.accentForeground : Theme.taskCheckboxOutline
            Behavior on border.color {
                ColorAnimation {
                    duration: Theme.hoverFeedbackDuration
                }
            }
            Rectangle {
                anchors.fill: parent
                radius: width / 2
                color: Theme.accentPrimary
                opacity: root._reveal
            }
            PlaybackIcon {
                anchors.centerIn: parent
                width: Theme.taskCheckmarkSize
                height: width
                icon: "confirm"
                color: Theme.taskCheckmarkColor
                opacity: root._reveal
                scale: Theme.taskCheckmarkInitialScale + (1 - Theme.taskCheckmarkInitialScale)
                       * root._reveal
            }
        }
    }
    Behavior on _reveal {
        enabled: root._ready
        NumberAnimation {
            duration: Theme.taskCheckboxDuration
            easing.type: Easing.OutCubic
        }
    }
}
