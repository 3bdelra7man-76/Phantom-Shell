import QtQuick
import QtQuick.Controls.Basic as Controls
import qs.core

Controls.ScrollBar {
    id: root
    padding: Theme.scrollBarPadding
    contentItem: Rectangle {
        implicitWidth: Theme.scrollBarWidth
        implicitHeight: Theme.scrollBarWidth
        radius: width / 2
        opacity: root.size < 1 && root.policy !== Controls.ScrollBar.AlwaysOff ? 1 : 0
        color: root.pressed || root.hovered ? Theme.scrollBarActive : Theme.scrollBarIdle
        Behavior on color {
            ColorAnimation {
                duration: Theme.hoverFeedbackDuration
            }
        }
    }
    background: Item {}
    HoverHandler {
        enabled: root.enabled && root.size < 1
        cursorShape: Qt.PointingHandCursor
        blocking: false
    }
}
