import QtQuick
import Quickshell
import Quickshell.Io
import "Countdown.js" as C
import "Lang.js" as L

// The pomodoro as a tile. A click starts it, then pauses and resumes; a right
// click ends it. The countdown itself lives in the bar (MiyabiTimer): this reads
// the state it keeps on disk and asks for changes through the IPC.
PaperButton {
    id: root

    property bool live: true
    property var state_: null
    property real now: Date.now()
    readonly property bool running: state_ !== null && !C.due(state_, now)
    readonly property bool paused: running && state_.paused > 0
    readonly property string phase: !running ? "" : paused ? L.t("Paused")
        : state_.kind === "timer" ? L.t("Timer")
        : (state_.kind === "focus" ? L.t("Focus") : state_.kind === "long" ? L.t("Long rest") : L.t("Rest")) + " " + state_.round + "/" + C.ROUNDS

    icon: paused ? "pause" : "timer"
    label: L.t("FOCUS")
    detail: running ? C.text(C.left(state_, now)) + " · " + phase : "Pomodoro 25/5"
    selected: running
    rightClick: true

    function ask(what) {
        Quickshell.execDetached(["ryoku-shell", "ipc", "call", "miyabi"].concat(what));
        again.restart();
    }
    onActivated: ask(running ? ["timerPause"] : ["pomodoro"])
    onSecondary: if (running) ask(["timer", "0"])
    onLiveChanged: if (live) file.reload()

    Timer { id: again; interval: 500; onTriggered: file.reload() }
    Timer {
        interval: 1000; repeat: true; triggeredOnStart: true
        running: root.live && root.visible && root.state_ !== null
        onTriggered: root.now = Date.now()
    }
    FileView {
        id: file
        path: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/ryoku/miyabi/timer.json"
        printErrors: false
        watchChanges: true
        onFileChanged: reload()
        onLoaded: { root.now = Date.now(); root.state_ = C.restore(file.text()); }
    }
}
