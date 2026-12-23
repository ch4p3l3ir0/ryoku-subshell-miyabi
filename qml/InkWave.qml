import QtQuick
import QtQuick.Shapes
import shell.services as Shell

// A line of ink that moves with the music and is gone in silence. The shell
// listens to the sound only while some `on` line is on screen.
Item {
    id: root

    property color ink: "white"
    property real thick: 1.2
    property bool on: false
    readonly property bool listening: on && visible
    readonly property string owner: "miyabi-wave-" + Math.random().toString(36).slice(2)
    property real phase: 0
    property var line: []

    onListeningChanged: Shell.AudioBars.setActive(root.owner, root.listening)
    Component.onCompleted: if (listening) Shell.AudioBars.setActive(root.owner, true)
    Component.onDestruction: Shell.AudioBars.setActive(root.owner, false)

    opacity: listening && !Shell.AudioBars.silent ? 0.85 : 0
    Behavior on opacity { NumberAnimation { duration: 300 } }

    function trace() {
        const bands = Shell.AudioBars.levels, n = bands.length;
        const w = root.width, mid = root.height / 2, room = mid - root.thick / 2;
        if (!n || w < 4) return;
        root.phase += 0.16;
        const steps = Math.max(12, Math.round(w / 4)), out = [];
        for (let i = 0; i <= steps; ++i) {
            const t = i / steps, at = Math.round(t * (n - 1));
            // a few bands together: one loud note bends the line, it does not dent it
            let sum = 0, seen = 0;
            for (let j = Math.max(0, at - 4); j <= Math.min(n - 1, at + 4); ++j) { sum += bands[j]; ++seen; }
            const level = sum / seen * 2.2;
            // lifted off the paper at both ends
            const taper = Math.sin(Math.PI * t);
            out.push(Qt.point(t * w, mid + Math.sin(t * w * 0.16 - root.phase) * Math.min(1, level) * taper * room));
        }
        root.line = out;
    }
    Connections {
        target: Shell.AudioBars
        enabled: root.listening
        function onLevelsChanged() { root.trace(); }
    }

    Shape {
        anchors.fill: parent
        visible: root.opacity > 0
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: root.ink
            strokeWidth: root.thick
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathPolyline { path: root.line }
        }
    }
}
