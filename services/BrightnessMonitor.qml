import QtQuick
import Quickshell
import Quickshell.Io
import qs.core

Scope {
    id: root

    required property string screenName
    property string _device: ""
    property real _level: NaN
    property bool _pending: false
    signal levelUpdated(real level)
    signal levelUnavailable

    function refresh(): void {
        if (snapshot.running) {
            _pending = true;
            return;
        }
        _pending = false;
        snapshot.connector = screenName;
        snapshot.overrideDevice = Config.backlightDevice;
        snapshot.running = true;
    }

    function readSample(text: string): void {
        if (snapshot.connector !== screenName || snapshot.overrideDevice !== Config.backlightDevice)
            return;
        const match = /^([^\t\n]+)\t([0-9]+)\t([0-9]+)$/.exec(text.trim());
        if (!match || Number(match[3]) <= 0) {
            _device = "";
            _level = NaN;
            levelUnavailable();
            return;
        }
        const ratio = Number(match[2]) / Number(match[3]);
        const sameDevice = _device === match[1] && Number.isFinite(_level);
        const changed = ratio !== _level;
        _device = match[1];
        _level = ratio;
        if (sameDevice && changed)
            levelUpdated(ratio);
        else if (!sameDevice)
            levelUnavailable();
    }

    onScreenNameChanged: resetDevice()
    function resetDevice(): void {
        _device = "";
        _level = NaN;
        levelUnavailable();
        Qt.callLater(refresh);
    }
    Connections {
        target: Config
        function onBacklightDeviceChanged(): void {
            root.resetDevice();
        }
    }

    // The kernel emits backlight uevents for sysfs changes, firmware keys and
    // hotplug. One listener avoids a recurring subprocess or sysfs poll.
    Process {
        command: ["stdbuf", "-oL", "udevadm", "monitor", "--kernel", "--subsystem-match=backlight"]
        running: true
        onStarted: root.refresh()
        stdout: SplitParser {
            onRead: line => {
                if (/^KERNEL\[[^\n]*\]\s+(add|change|remove)\s/m.test(line))
                    root.refresh();
            }
        }
    }
    Process {
        id: snapshot
        property string connector
        property string overrideDevice
        command: ["sh", Quickshell.shellPath("scripts/read-backlight.sh"), connector,
            overrideDevice]
        stdout: StdioCollector {
            onStreamFinished: root.readSample(text)
        }
        onExited: {
            if (root._pending)
                Qt.callLater(root.refresh);
        }
    }
}
