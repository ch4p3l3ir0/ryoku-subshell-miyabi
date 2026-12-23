import QtQuick
import Quickshell.Io
import shell.services as Shell

// Steady noise to work or sleep to. ffmpeg makes it as it plays, so there is no
// loop to hear; it lives in the bar and goes on with the sheet closed. Its level
// is its own stream's, which PipeWire remembers.
Item {
    id: root

    readonly property string app: "Miyabi Noise"
    readonly property var kinds: ["white", "pink", "brown", "waves"]
    // What plays, or "".
    property string kind: ""
    property bool failed: false
    readonly property var stream: Shell.Audio.streams.filter(Shell.Audio.alive)
        .find(n => (n.properties || ({}))["application.name"] === root.app) || null

    // Brought to a similar loudness, well below a voice.
    readonly property var gains: ({ white: 0.045, pink: 0.16, brown: 0.3, waves: 0.42 })

    function source(kind) {
        const one = seed => "anoisesrc=color=" + (kind === "waves" ? "brown" : kind) + ":amplitude=0.5:sample_rate=48000:seed=" + seed;
        // a different noise in each ear sounds like a room, not like a point
        const base = Math.floor(Math.random() * 1e6);
        return one(base) + "[l];" + one(base + 1) + "[r];[l][r]join=inputs=2:channel_layout=stereo,"
            + (kind === "waves" ? "tremolo=f=0.1:d=0.75," : "")
            + "volume=" + root.gains[kind] + ",afade=t=in:d=1.5";
    }
    function play(kind) {
        root.failed = false;
        root.kind = root.kinds.indexOf(kind) >= 0 ? kind : "";
        player.running = false;
        if (root.kind.length > 0) again.restart();
    }
    function toggle(kind) { root.play(root.kind === kind ? "" : kind) }

    // The old one ends first.
    Timer {
        id: again
        interval: 120
        onTriggered: {
            if (player.running) return again.restart();
            // pdeathsig: it must not outlive the bar, which is what can stop it
            player.command = ["setpriv", "--pdeathsig", "TERM", "ffmpeg", "-nostdin", "-hide_banner", "-loglevel", "error",
                "-filter_complex", root.source(root.kind), "-f", "pulse", "-name", root.app, "-buffer_duration", "200", "noise"];
            player.running = true;
        }
    }
    Process {
        id: player
        onExited: if (!again.running && root.kind.length > 0) { root.kind = ""; root.failed = true; }
    }
}
