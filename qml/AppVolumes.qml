pragma ComponentBehavior: Bound

import QtQuick
import shell.services as Shell
import "Lang.js" as L

// One level per app that is playing sound: the music down, the call up. The
// arrow sends one app to another output.
Column {
    id: root

    required property var pal
    property real k: 1
    // The app whose outputs are listed.
    property var routing: null
    readonly property bool canRoute: Shell.Audio.outputs.length > 1
    readonly property var streams: Shell.Audio.streams.filter(Shell.Audio.alive)
        // the ambience has its own card
        .filter(n => !((n.properties || ({}))["application.name"] || "").toString().startsWith("Miyabi ")).slice(0, 6)

    width: parent ? parent.width : 100
    spacing: Math.round(6 * k)

    Eyebrow { width: parent.width; pal: root.pal; k: root.k; text: L.t("APPS") }
    Text {
        visible: root.streams.length === 0
        text: L.t("No app is playing sound")
        color: root.pal.inkMuted
        font.family: root.pal.text
        font.pixelSize: Math.round(12 * root.k)
    }
    Repeater {
        model: root.streams
        Column {
            id: app
            required property var modelData
            readonly property var audio: modelData.audio
            readonly property bool off: !!(audio && audio.muted)
            width: root.width
            Text {
                x: Math.round(44 * root.k)
                width: parent.width - x
                text: Shell.Audio.streamName(app.modelData)
                color: root.pal.inkMuted
                font.family: root.pal.text
                font.pixelSize: Math.round(11 * root.k)
                elide: Text.ElideRight
            }
            LevelRow {
                pal: root.pal
                k: root.k
                image: Shell.Audio.streamIcon(app.modelData)
                icon: app.off ? "volume_off" : "volume_up"
                glyphIsButton: true
                level: app.audio ? Math.max(0, Math.min(1, app.audio.volume)) : 0
                urgent: app.off
                readout: app.off ? L.t("MUTE") : Math.round(level * 100) + "%"
                onMoved: v => Shell.Audio.setNodeVolume(app.modelData, v)
                onGlyphClicked: if (app.audio) app.audio.muted = !app.audio.muted
                arrowRoom: true
                expandable: root.canRoute
                expanded: root.routing === app.modelData.id
                onExpandClicked: root.routing = expanded ? null : app.modelData.id
            }
            AudioDevices {
                pal: root.pal
                k: root.k
                stream: app.modelData
                open: root.canRoute && root.routing === app.modelData.id
            }
        }
    }
}
