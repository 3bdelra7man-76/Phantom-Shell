pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property PwNode output: Pipewire.defaultAudioSink
    readonly property PwNodeAudio audio: output?.audio ?? null
    readonly property bool available: output?.ready === true && (audio?.volumes.length ?? 0) > 0
    readonly property real level: available ? audio.volume : NaN
    readonly property bool muted: available && audio.muted
    property PwNode _sampledOutput: null
    property real _lastLevel: NaN
    property bool _lastMuted: false
    signal levelUpdated(real level, bool muted)
    signal levelUnavailable

    PwObjectTracker {
        objects: root.output ? [root.output] : []
    }

    function sample(): void {
        if (!available || !Number.isFinite(level) || level < 0) {
            _sampledOutput = null;
            _lastLevel = NaN;
            levelUnavailable();
            return;
        }
        const sameOutput = _sampledOutput === output && Number.isFinite(_lastLevel);
        // ALSA/route readback can round the same setting slightly differently.
        const changed = Math.abs(level - _lastLevel) >= 0.0005 || muted !== _lastMuted;
        _sampledOutput = output;
        if (changed || !sameOutput)
            _lastLevel = level;
        _lastMuted = muted;
        if (sameOutput && changed)
            levelUpdated(level, muted);
        else if (!sameOutput)
            levelUnavailable();
    }

    // Native PipeWire properties can update together in one dispatch.
    onOutputChanged: Qt.callLater(sample)
    onAvailableChanged: Qt.callLater(sample)
    onLevelChanged: Qt.callLater(sample)
    onMutedChanged: Qt.callLater(sample)
}
