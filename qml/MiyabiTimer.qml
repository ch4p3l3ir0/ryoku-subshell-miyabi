import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Shell
import "Countdown.js" as C
import "Lang.js" as L

// The clock's countdown. It is kept on disk, so a shell reload does not lose it.
Item {
    id: root

    property var state_: null
    property real now: Date.now()
    readonly property bool running: state_ !== null
    readonly property bool paused: running && state_.paused > 0
    readonly property real remaining: running ? C.left(state_, now) : 0
    readonly property string text: running ? C.text(remaining) : ""
    readonly property real done: running ? 1 - remaining / state_.total : 0
    readonly property string label: !running ? "" : state_.kind === "timer" ? (state_.note || L.t("Timer"))
        : phase(state_.kind) + "  " + state_.round + "/" + C.ROUNDS

    readonly property string dir: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/ryoku/miyabi"

    function phase(kind) { return kind === "focus" ? L.t("Focus") : kind === "long" ? L.t("Long rest") : L.t("Rest") }
    function set(next) {
        root.now = Date.now();
        root.state_ = next;
        file.setText(next ? JSON.stringify(next) : "{}");
    }
    function start(minutes, note) { root.set(C.timer(minutes, note, Date.now())) }
    function pomodoro() { root.set(C.pomodoro(Date.now())) }
    function toggle() { if (root.running) root.set(C.toggle(root.state_, Date.now())) }
    function add(minutes) { if (root.running) root.set(C.add(root.state_, minutes, Date.now())) }
    function stop() { root.set(null) }

    function tick() {
        root.now = Date.now();
        const was = root.state_;
        if (!was || !C.due(was, root.now)) return;
        const next = C.stale(was, root.now) ? null : C.next(was, root.now);
        root.set(next);
        root.tell(was.kind === "timer" ? (was.note || L.t("Time is up")) : next ? root.phase(next.kind) : L.t("Pomodoro finished"),
            was.kind === "timer" ? (was.note ? L.t("Time is up") : "") + (was.note ? "" : Math.round(was.total / 60000) + " min")
                : next ? Math.round(next.total / 60000) + " min" : "");
    }
    function tell(title, body) {
        Quickshell.execDetached(["notify-send", "-a", "Miyabi", "-i", "material:timer", "--", title, body]);
        if (!Shell.Toggles.dnd)
            Quickshell.execDetached(["pw-play", "/usr/share/sounds/freedesktop/stereo/complete.oga"]);
    }

    Timer { interval: 1000; repeat: true; running: root.running && !root.paused; onTriggered: root.tick() }

    FileView {
        id: file
        path: root.dir + "/timer.json"
        printErrors: false
        atomicWrites: true
        onLoaded: { if (!root.running) root.state_ = C.restore(file.text()); root.now = Date.now(); }
    }
    Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", root.dir])
}
