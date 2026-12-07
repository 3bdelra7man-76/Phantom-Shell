pragma Singleton

import Quickshell

Singleton {
    property string timeFormat: "HH:mm"
    property string dateFormat: "ddd, d MMM"

    // The notch is always flush with the screen edge; only widgets have an inset.
    property int widgetsTopInset: 2
    // Empty uses the platform's default screen. Otherwise use e.g. "eDP-1".
    property string screenName: ""
    property int progressRefreshInterval: 1000
    // Unsupported compositors retain the same readable tinted material.
    property bool backgroundBlurEnabled: true
    // Optional sysfs device basename for screens without a direct DRM mapping.
    property string backlightDevice: ""
    property int osdTimeout: 2000
}
