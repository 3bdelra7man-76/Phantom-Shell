import QtQuick
import QtQuick.Shapes
import qs.core

// Static vector light, cropped by the enclosing material's contour.
Shape {
    id: root
    required property color color
    preferredRendererType: Shape.CurveRenderer
    ShapePath {
        strokeColor: "transparent"
        fillGradient: RadialGradient {
            centerX: root.width / 2
            centerY: root.height / 2
            centerRadius: Math.max(root.width, root.height) / 2
            focalX: centerX
            focalY: centerY
            GradientStop {
                position: 0
                color: root.color
            }
            GradientStop {
                position: Theme.lightFalloffPosition
                color: Qt.alpha(root.color, root.color.a * Theme.lightFalloffOpacity)
            }
            GradientStop {
                position: 1
                color: "transparent"
            }
        }
        PathRectangle {
            width: root.width
            height: root.height
        }
    }
}
