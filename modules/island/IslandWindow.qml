import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core

PanelWindow {
    id: root
    readonly property alias islandItem: island
    readonly property ShellScreen targetScreen: screen

    // An empty or unmatched name lets the platform choose its default screen.
    screen: Quickshell.screens.find(output => output.name === Config.screenName) ?? null
    // Full width makes the notch's horizontal center a screen coordinate,
    // independent of the number or width of widgets on its right.
    anchors {
        top: true
        left: true
        right: true
    }
    // Resizing a Wayland surface on every frame stalls configure/commit cycles
    // on Niri. Reserve a fixed transparent canvas; the input mask stays compact.
    implicitHeight: Math.ceil(island.canvasHeight)
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "qp-island"
    // OnDemand requires a pointer click on Niri. A visible calendar owns
    // keyboard input from the moment its shortcut opens it.
    WlrLayershell.keyboardFocus: island.calendarOpen && !island.osdActive
                                 ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    // Conservative, rounded regions stay wholly INSIDE the painted silhouette.
    // Omit the concave shoulder cutouts and the unused fixed-size canvas.
    // Keep compositor filtering out of the geometry transition. The same dark
    // tint is used while moving; native frost returns at the settled contour.
    BackgroundEffect.blurRegion: Config.backgroundBlurEnabled && island.surfaceSettled ? glassBlur :
                                                                                         null
    Region {
        id: glassBlur
        Region {
            x: Math.ceil(island.panelBody.x)
            width: Math.max(0, Math.floor(island.panelBody.x + island.panelBody.width) - x)
            height: Math.floor(island.panelBody.height)
            topLeftRadius: 0
            topRightRadius: 0
            bottomLeftRadius: Math.ceil(island.notchSurface.bottomRadius)
            bottomRightRadius: bottomLeftRadius
        }
        Region {
            x: Math.ceil(island.widgetsSurface.x)
            y: Math.ceil(island.widgetsSurface.y)
            width: Math.max(0, Math.floor(island.widgetsSurface.x + island.widgetsSurface.width)
                            - x)
            height: Math.floor(island.widgetsSurface.height)
            radius: Math.ceil(height / 2)
        }
    }
    // Only the compact artwork and expanded solid body receive input. Shoulder
    // cutouts and the unused full-width strip always pass through to the desktop.
    mask: Region {
        Region {
            x: Math.floor(island.musicPresentation.x)
            y: Math.floor(island.musicPresentation.y)
            width: island.compactInputEnabled ? Math.ceil(island.musicPresentation.width) : 0
            height: width
            shape: RegionShape.Ellipse
        }
        Region {
            x: Math.ceil(island.panelBody.x)
            width: {
                if (!island.panelInputEnabled)
                    return 0;
                const right = Math.floor(island.panelBody.x + island.panelBody.width);
                return Math.max(0, right - x);
            }
            height: island.panelInputEnabled ? Math.floor(island.panelBody.height) : 0
            topLeftRadius: 0
            topRightRadius: 0
            bottomLeftRadius: Math.ceil(island.notchSurface.bottomRadius)
            bottomRightRadius: bottomLeftRadius
        }
    }

    Island {
        id: island
        anchors.fill: parent
        active: root.visible && root.backingWindowVisible
        screenHeight: root.targetScreen.height
        screenPixelDensity: root.targetScreen.logicalPixelDensity
        screenName: root.targetScreen.name
    }

    ScreenFrameWindow {
        screen: root.screen
        visible: root.visible
        openingWidth: island.frameOpeningWidth
    }

    OutsideClickCatcher {
        screen: root.screen
        armed: root.backingWindowVisible && island.activePanel !== ""
        dragging: island.dragging
        onDismissRequested: island.closePanel()
    }
}
