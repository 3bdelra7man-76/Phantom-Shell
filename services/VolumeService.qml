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
    readonly property PwNode input: Pipewire.defaultAudioSource
    readonly property PwNodeAudio inputAudio: input?.audio ?? null
    readonly property bool microphoneAvailable: input?.ready === true && (inputAudio
                                                                          ?.volumes.length ?? 0) > 0
    readonly property bool microphoneMuted: microphoneAvailable && inputAudio.muted
    property PwNode _sampledOutput: null
    property real _lastLevel: NaN
    property bool _lastMuted: false
    property PwNode _sampledInput: null
    property bool _lastMicrophoneMuted: false
    signal levelUpdated(real level, bool muted)
    signal levelUnavailable
    signal microphoneMuteUpdated(bool muted)
    signal microphoneUnavailable

    PwObjectTracker {
        objects: [root.output, root.input].filter(node => node !== null)
    }

    function sampleMicrophone(): void {
        const current = microphoneAvailable ? input : null;
        const sameInput = current !== null && current === _sampledInput;
        const changed = microphoneMuted !== _lastMicrophoneMuted;
        _sampledInput = current;
        _lastMicrophoneMuted = microphoneMuted;
        if (sameInput && changed)
            microphoneMuteUpdated(microphoneMuted);
        else if (!sameInput)
            microphoneUnavailable();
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
    onInputChanged: Qt.callLater(sampleMicrophone)
    onMicrophoneAvailableChanged: Qt.callLater(sampleMicrophone)
    onMicrophoneMutedChanged: Qt.callLater(sampleMicrophone)
}
