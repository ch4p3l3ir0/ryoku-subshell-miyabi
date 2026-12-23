pragma ComponentBehavior: Bound

import QtQml.Models
import QtQuick
import Quickshell.Io
import shell.services as Shell

// Rain, a fire, birds: recordings that loop, alone or several together (their
// authors are in assets/ambience/LICENSES.md). It lives in the bar and goes on
// with the sheet closed. Each sound is a stream of its own, so each has its own
// level, which PipeWire remembers.
Item {
    id: root

    readonly property var kinds: ["rain", "storm", "stream", "waves", "fire", "wind", "birds", "night"]
    // What plays, in the order it was started.
    property var playing: []
    property bool failed: false

    readonly property string folder: decodeURIComponent(Qt.resolvedUrl("assets/ambience/").toString().replace(/^file:\/\//, ""))

    function app(kind) { return "Miyabi " + kind }
    function streamOf(kind) {
        return Shell.Audio.streams.filter(Shell.Audio.alive)
            .find(n => (n.properties || ({}))["application.name"] === root.app(kind)) || null;
    }
    function toggle(kind) {
        if (root.kinds.indexOf(kind) < 0) return;
        root.failed = false;
        root.playing = root.playing.indexOf(kind) >= 0 ? root.playing.filter(k => k !== kind) : root.playing.concat([kind]);
    }
    function stop() { root.failed = false; root.playing = []; }

    Instantiator {
        model: root.kinds
        Process {
            id: player
            required property string modelData
            readonly property bool wanted: root.playing.indexOf(modelData) >= 0
            // pdeathsig: it must not outlive the bar, which is what can stop it
            command: ["setpriv", "--pdeathsig", "TERM", "ffmpeg", "-nostdin", "-hide_banner", "-loglevel", "error",
                "-stream_loop", "-1", "-i", root.folder + modelData + ".ogg", "-af", "afade=t=in:d=1.5",
                "-f", "pulse", "-name", root.app(modelData), "-buffer_duration", "200", modelData]
            // Asked for again while the old one was still ending: start once it has.
            property bool ending: false
            onWantedChanged: {
                if (!wanted) { ending = running; running = false; }
                else if (!ending) running = true;
            }
            onExited: {
                const asked = ending;
                ending = false;
                if (!wanted) return;
                if (asked) { running = true; return; }
                root.playing = root.playing.filter(k => k !== modelData);
                root.failed = true;
            }
        }
    }
}
