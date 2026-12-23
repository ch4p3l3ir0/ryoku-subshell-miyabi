import QtQuick
import shell.services as Shell

// Brightness of external monitors, over DDC through Ryoku's Devices service
// (it looks for them only while something here is `live`). One row per monitor.
Column {
    id: root

    required property var pal
    property real k: 1
    property bool live: true
    readonly property var monitors: Shell.Devices.ddcMonitors || []

    function own(on) {
        if (on) { Shell.Devices.startProbes(root); root.read(); }
        else Shell.Devices.stopProbes(root);
    }
    function read() {
        if (root.live)
            for (const m of root.monitors) Shell.Devices.readBrightness(String(m.bus));
    }
    onLiveChanged: own(live)
    onMonitorsChanged: read()
    Component.onCompleted: own(live)
    Component.onDestruction: Shell.Devices.stopProbes(root)

    width: parent ? parent.width : 100
    spacing: Math.round(4 * k)

    Repeater {
        model: root.monitors
        LevelRow {
            required property var modelData
            readonly property string bus: String(modelData.bus)
            readonly property var now: Shell.Devices.ddcLevels[bus]
            readonly property bool known: now !== undefined && now >= 0
            pal: root.pal
            k: root.k
            icon: "brightness_6"
            arrowRoom: true
            // The monitor's own floor is kept clear: 5% is still readable.
            minLevel: 0.05
            enabled: known
            opacity: known ? 1 : 0.45
            level: known ? now / 100 : 0
            readout: known ? now + "%" : "…"
            onMoved: v => Shell.Devices.setBrightness(bus, Math.round(v * 100))
        }
    }
}
