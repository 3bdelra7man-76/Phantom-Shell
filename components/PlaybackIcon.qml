import QtQuick
import QtQuick.Shapes
import qs.core

Item {
    id: root

    required property string icon
    property color color: icon === "pause" ? Theme.pauseIcon : Theme.accentForeground
    readonly property string speaker: "M2 9 H6 L11 5 V19 L6 15 H2 Z"
    readonly property string soundWave: "M14 8 Q19 12 14 16 L13 14.6 Q16 12 13 9.4 Z"
    readonly property string outerWave: "M17 5 Q25 12 17 19 L16 17.5 Q22 12 16 6.5 Z"
    readonly property string sunRays:
        "M11 1 H13 V4 H11 Z M11 20 H13 V23 H11 Z M1 11 H4 V13 H1 Z M20 11 H23 V13 H20 Z M3.5 5 L5 3.5 L7 5.5 L5.5 7 Z M17 5.5 L19 3.5 L20.5 5 L18.5 7 Z M3.5 19 L5.5 17 L7 18.5 L5 20.5 Z M17 18.5 L18.5 17 L20.5 19 L19 20.5 Z"
    readonly property string sunDisc: "M12 6 A6 6 0 1 0 12 18 A6 6 0 1 0 12 6 Z"
    readonly property string path: {
        switch (icon) {
        case "previous":
            return "M5 5 H8 V19 H5 Z M19 5 V19 L9 12 Z";
        case "next":
            return "M16 5 H19 V19 H16 Z M5 5 L15 12 L5 19 Z";
        case "play":
            return "M8 5 L20 12 L8 19 Z";
        case "music":
            return "M9 4 L21 2 V16 C21 21 14 22 14 18 C14 15 17 14 19 15 V7 L11 9 V19 C11 24 4 24 4 20 C4 17 7 16 9 17 Z";
        case "pause":
            return "M6 5 H10 V19 H6 Z M14 5 H18 V19 H14 Z";
        case "volume-muted":
            return speaker
                    + " M14 9 L15.5 7.5 L18 10 L20.5 7.5 L22 9 L19.5 12 L22 15 L20.5 16.5 L18 14 L15.5 16.5 L14 15 L16.5 12 Z";
        case "volume-zero":
            return "M7 9 H11 L16 5 V19 L11 15 H7 Z";
        case "volume-low":
            return speaker + " M14 10 H16 V14 H14 Z";
        case "volume-medium":
            return speaker + soundWave;
        case "volume-high":
            return speaker + soundWave + outerWave;
        case "brightness-low":
            return sunDisc
                    + " M12 8 A4 4 0 1 0 12 16 A4 4 0 1 0 12 8 Z M11 2 H13 V4 H11 Z M11 20 H13 V22 H11 Z M2 11 H4 V13 H2 Z M20 11 H22 V13 H20 Z";
        case "brightness-medium":
            return sunDisc + " M12 8 A4 4 0 1 0 12 16 Z" + sunRays;
        case "brightness-high":
            return sunDisc + sunRays;
        case "microphone":
            return "M12 2 A4 4 0 0 0 8 6 V11 A4 4 0 0 0 16 11 V6 A4 4 0 0 0 12 2 Z M4 10 H6 V11 A6 6 0 0 0 18 11 V10 H20 V11 A8 8 0 0 1 13 18.94 V21 H16 V23 H8 V21 H11 V18.94 A8 8 0 0 1 4 11 Z";
        case "microphone-slash":
            return "M3 2 L22 21 L20.5 22.5 L1.5 3.5 Z";
        case "stop":
            return "M6 6 H18 V18 H6 Z";
        case "calendar":
            return "M5 2 H7 V5 H17 V2 H19 V5 H22 V22 H2 V5 H5 Z M4 10 V20 H20 V10 Z M6 12 H9 V15 H6 Z M11 12 H14 V15 H11 Z M16 12 H19 V15 H16 Z M6 16 H9 V19 H6 Z M11 16 H14 V19 H11 Z";
        case "left":
            return "M15 3 L6 12 L15 21 L17 19 L10 12 L17 5 Z";
        case "right":
            return "M9 3 L18 12 L9 21 L7 19 L14 12 L7 5 Z";
        case "close":
            return "M5 3 L12 10 L19 3 L21 5 L14 12 L21 19 L19 21 L12 14 L5 21 L3 19 L10 12 L3 5 Z";
        case "add":
            return "M11 4 H13 V11 H20 V13 H13 V20 H11 V13 H4 V11 H11 Z";
        case "edit":
            return "M4 16 L15 5 L19 9 L8 20 L3 21 Z M16 4 L18 2 L22 6 L20 8 Z";
        case "delete":
            return "M4 5 H9 V3 H15 V5 H20 V7 H4 Z M6 9 H18 L17 22 H7 Z";
        case "confirm":
            return "M3 12 L8 17 L20 4 L22 6 L8 21 L1 14 Z";
        case "unchecked":
            return "M3 3 H21 V21 H3 Z M5 5 V19 H19 V5 Z";
        case "checked":
            return "M3 3 H21 V21 H3 Z M5 12 L10 17 L19 7 L17 5 L10 13 L7 10 Z";
        default:
            return "";
        }
    }
    implicitWidth: Theme.controlIconSize
    implicitHeight: implicitWidth

    // Playback and task actions share one filled 24-unit vector grid.
    Shape {
        anchors.centerIn: parent
        width: 24
        height: 24
        scale: Math.min(root.width, root.height) / 24
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: root.color
            strokeColor: "transparent"
            PathSvg {
                path: root.path
            }
        }
    }
}
