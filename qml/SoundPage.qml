pragma ComponentBehavior: Bound

import shell.barkit as Style
import QtQuick
import Quickshell.Io
import Quickshell.Services.Pipewire
import shell.services as Shell
import "Lang.js" as L

// The Sound sheet 音: where sound comes out (with the equalizer), the
// microphone (its level, who listens to it, a way to hear yourself) and the
// apps, each with its own level and output.
Column {
    id: page

    required property var pal
    property real k: 1
    // The output, as the bar has it.
    property real level: 0
    property bool muted: false
    // The sounds the bar plays (MiyabiAmbience).
    property var ambience: null
    signal levelSet(real level)
    signal muteToggled()

    property bool presetsOpen: false
    property bool micsOpen: false
    // Listening back: "", "speak", "play" or "failed".
    property string check: ""

    readonly property var source: Shell.Audio.source && Shell.Audio.source.audio ? Shell.Audio.source : null
    readonly property bool micOff: source ? source.audio.muted : false
    readonly property var outputs: Shell.Audio.outputs.filter(Shell.Audio.alive)
    // Apps on the microphone; one that records the computer's own sound is not.
    readonly property var listeners: {
        const names = [];
        for (const n of Shell.Audio.captureStreams.filter(Shell.Audio.alive)) {
            const p = n.properties || ({});
            if (String(p["stream.capture.sink"]) === "true" || p["application.name"] === "pw-record") continue;
            const name = Shell.Audio.streamName(n).replace(/\s+input$/i, "");
            if (names.indexOf(name) < 0) names.push(name);
        }
        return names;
    }

    function px(v) { return Math.round(v * page.k) }

    spacing: px(12)

    component Card: Style.StyleRect {
        default property alias content: inside.data
        width: page.width
        height: inside.implicitHeight + page.px(20)
        radius: page.px(page.pal.radiusM)
        color: page.pal.raised
        border.width: 1
        border.color: page.pal.lineSoft
        Column {
            id: inside
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: page.px(10) }
            spacing: page.px(6)
        }
    }

    // One choice of a few: an icon over its name.
    component Tile: Style.StyleRect {
        id: tile
        property bool on: false
        property string icon: ""
        property string label: ""
        signal used()
        height: page.px(50)
        radius: page.px(page.pal.radiusM)
        color: on ? page.pal.sealTint : (area.pressed ? page.pal.press : (area.containsMouse ? page.pal.hover : page.pal.raised))
        border.width: 1
        border.color: on ? page.pal.sealEdge : (area.containsMouse ? page.pal.lineStrong : page.pal.lineSoft)
        Behavior on color { enabled: page.pal.animate; ColorAnimation { duration: 120 } }
        Column {
            anchors { left: parent.left; right: parent.right; margins: page.px(5); verticalCenter: parent.verticalCenter }
            spacing: page.px(3)
            MiyabiIcon {
                anchors.horizontalCenter: parent.horizontalCenter
                text: tile.icon
                fill: tile.on ? 1 : 0
                color: tile.on ? page.pal.ink : page.pal.inkMuted
                font.pixelSize: page.px(19)
            }
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: tile.label
                color: tile.on ? page.pal.ink : page.pal.inkMuted
                font.family: page.pal.text
                font.pixelSize: page.px(9.5)
                font.weight: tile.on ? Font.DemiBold : Font.Normal
                elide: Text.ElideRight
            }
        }
        MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: tile.used() }
    }

    // Names the devices for the buttons; draws nothing.
    AudioDevices { id: names; pal: page.pal; k: page.k }

    Card {
        Eyebrow { width: parent.width; pal: page.pal; k: page.k; text: L.t("OUTPUT") }
        Grid {
            id: outs
            visible: page.outputs.length > 1
            width: parent.width
            columns: page.outputs.length === 2 || page.outputs.length === 4 ? 2 : 3
            spacing: page.px(6)
            Repeater {
                model: page.outputs
                Tile {
                    required property var modelData
                    width: Math.floor((outs.width - (outs.columns - 1) * outs.spacing) / outs.columns)
                    on: !!Shell.Audio.sink && Shell.Audio.sink.name === modelData.name
                    icon: names.iconOf(modelData)
                    label: names.nameOf(modelData)
                    onUsed: Shell.Audio.setOutput(modelData)
                }
            }
        }
        LevelRow {
            pal: page.pal
            k: page.k
            arrowRoom: true
            icon: page.muted ? "volume_off" : "volume_up"
            glyphIsButton: true
            level: page.level
            urgent: page.muted
            readout: page.muted ? L.t("MUTE") : Math.round(page.level * 100) + "%"
            onMoved: v => page.levelSet(v)
            onGlyphClicked: page.muteToggled()
        }
        // The equalizer: the icon turns it on and off, the arrow has the presets.
        // Its bands are in the Music sheet.
        Item {
            width: parent.width
            height: page.px(36)
            MouseArea {
                id: eqArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Shell.Equalizer.setOn(!Shell.Equalizer.on)
            }
            Style.StyleRect {
                id: eqBadge
                anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                width: page.px(32)
                height: width
                radius: page.px(page.pal.radiusM)
                color: Shell.Equalizer.on ? page.pal.seal : eqArea.containsMouse ? page.pal.hover : page.pal.raised
                border.width: 1
                border.color: Shell.Equalizer.on ? "transparent" : eqArea.containsMouse ? page.pal.lineStrong : page.pal.lineSoft
                Behavior on color { enabled: page.pal.animate; ColorAnimation { duration: 120 } }
                MiyabiIcon {
                    anchors.centerIn: parent
                    text: "graphic_eq"
                    color: Shell.Equalizer.on ? page.pal.onSeal : page.pal.ink
                    font.pixelSize: page.px(18)
                }
            }
            Text {
                anchors { left: eqBadge.right; leftMargin: page.px(12); verticalCenter: parent.verticalCenter }
                text: L.t("Equalizer")
                color: page.pal.ink
                font.family: page.pal.text
                font.pixelSize: page.px(12)
            }
            Text {
                anchors { right: eqArrow.left; rightMargin: page.px(4); verticalCenter: parent.verticalCenter }
                text: Shell.Equalizer.on ? L.t(Shell.Equalizer.preset) : L.t("Off")
                color: page.pal.inkMuted
                font.family: page.pal.text
                font.pixelSize: page.px(12)
            }
            Style.StyleRect {
                id: eqArrow
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                width: page.px(24)
                height: page.px(28)
                radius: page.px(page.pal.radiusS + 2)
                color: arrowArea.pressed ? page.pal.press : (arrowArea.containsMouse || page.presetsOpen ? page.pal.hover : "transparent")
                MiyabiIcon {
                    anchors.centerIn: parent
                    text: "expand_more"
                    color: arrowArea.containsMouse || page.presetsOpen ? page.pal.ink : page.pal.inkMuted
                    font.pixelSize: page.px(18)
                    rotation: page.presetsOpen ? 180 : 0
                    Behavior on rotation { enabled: page.pal.animate; NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                }
                MouseArea {
                    id: arrowArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: page.presetsOpen = !page.presetsOpen
                }
            }
        }
        Grid {
            id: presets
            visible: page.presetsOpen
            width: parent.width
            columns: 4
            spacing: page.px(5)
            Repeater {
                model: Shell.Equalizer.presets
                Style.StyleRect {
                    id: preset
                    required property string modelData
                    readonly property bool on: Shell.Equalizer.on && Shell.Equalizer.preset === modelData
                    width: Math.floor((presets.width - 3 * presets.spacing) / 4)
                    height: page.px(27)
                    radius: page.px(page.pal.radiusS + 2)
                    color: on ? page.pal.sealTint : (presetArea.pressed ? page.pal.press : (presetArea.containsMouse ? page.pal.hover : "transparent"))
                    border.width: 1
                    border.color: on ? page.pal.sealEdge : (presetArea.containsMouse ? page.pal.lineStrong : page.pal.line)
                    Text {
                        anchors.centerIn: parent
                        text: L.t(preset.modelData)
                        color: page.pal.ink
                        font.family: page.pal.text
                        font.pixelSize: page.px(11)
                    }
                    MouseArea {
                        id: presetArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            Shell.Equalizer.applyPreset(preset.modelData);
                            if (!Shell.Equalizer.on) Shell.Equalizer.setOn(true);
                        }
                    }
                }
            }
        }
    }

    Card {
        visible: page.source !== null
        Eyebrow { width: parent.width; pal: page.pal; k: page.k; text: L.t("MICROPHONE") }
        LevelRow {
            pal: page.pal
            k: page.k
            icon: page.micOff ? "mic_off" : "mic"
            glyphIsButton: true
            level: page.source ? Math.max(0, Math.min(1, page.source.audio.volume)) : 0
            urgent: page.micOff
            readout: page.micOff ? L.t("MUTE") : Math.round(level * 100) + "%"
            onMoved: v => Shell.Audio.setNodeVolume(page.source, v)
            onGlyphClicked: Shell.Toggles.toggleMic()
            expandable: true
            expanded: page.micsOpen
            onExpandClicked: page.micsOpen = !page.micsOpen
        }
        AudioDevices { pal: page.pal; k: page.k; input: true; open: page.micsOpen }

        // What the microphone hears. Not on a Bluetooth headset: opening its
        // microphone would drop its sound to call quality.
        Item {
            visible: meter.watching
            width: parent.width
            height: page.px(10)
            PwNodePeakMonitor {
                id: meter
                readonly property bool watching: page.source !== null && !Shell.Audio.isBluez(page.source)
                node: page.source
                enabled: watching && !page.micOff
            }
            Row {
                id: cells
                anchors { left: parent.left; leftMargin: page.px(44); right: parent.right; verticalCenter: parent.verticalCenter }
                spacing: page.px(3)
                readonly property int count: 24
                // -48 dB (a quiet room) to 0 dB, falling back slowly so that speech reads as a
                // level. Quickshell gives the cube root of the peak, hence 60 and not 20.
                property real loud: 0
                readonly property real heard: {
                    let top = 0;
                    if (meter.enabled) for (const p of meter.peaks) top = Math.max(top, p);
                    return top > 0 ? Math.max(0, Math.min(1, 1 + 60 * Math.log(top) / Math.LN10 / 48)) : 0;
                }
                onHeardChanged: if (heard > loud) loud = heard
                Timer {
                    interval: 50; repeat: true; running: page.visible && cells.loud > cells.heard
                    onTriggered: cells.loud = Math.max(cells.heard, cells.loud - 0.03)
                }
                Repeater {
                    model: cells.count
                    Rectangle {
                        required property int index
                        width: (cells.width - (cells.count - 1) * cells.spacing) / cells.count
                        height: page.px(6)
                        radius: width / 2
                        color: index >= Math.round(cells.loud * cells.count) ? page.pal.hover
                            : index >= cells.count - 2 ? page.pal.urgent : page.pal.seal
                    }
                }
            }
        }

        Item {
            width: parent.width
            height: page.px(32)
            MiyabiIcon {
                id: ear
                anchors { left: parent.left; leftMargin: page.px(7); verticalCenter: parent.verticalCenter }
                text: page.listeners.length > 0 ? "hearing" : "hearing_disabled"
                color: page.listeners.length > 0 ? page.pal.seal : page.pal.inkFaint
                font.pixelSize: page.px(17)
            }
            Text {
                anchors { left: parent.left; leftMargin: page.px(44); right: hearBtn.left; rightMargin: page.px(8); verticalCenter: parent.verticalCenter }
                text: page.check === "failed" ? L.t("Nothing was recorded")
                    : page.listeners.length > 0 ? page.listeners.join(", ") : L.t("Not in use")
                color: page.check === "failed" ? page.pal.urgent : page.listeners.length > 0 ? page.pal.ink : page.pal.inkMuted
                font.family: page.pal.text
                font.pixelSize: page.px(12)
                elide: Text.ElideRight
            }
            ActionButton {
                id: hearBtn
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                pal: page.pal
                k: page.k
                implicitHeight: page.px(28)
                disabled: page.micOff
                primary: checker.running
                icon: page.check === "speak" ? "mic" : page.check === "play" ? "volume_up" : "record_voice_over"
                text: page.check === "speak" ? L.t("SPEAK…") : page.check === "play" ? L.t("PLAYING") : L.t("TEST")
                onActivated: {
                    if (checker.running) checker.running = false;
                    else { page.check = ""; checker.running = true; }
                }
            }
            Process {
                id: checker
                command: ["bash", decodeURIComponent(Qt.resolvedUrl("mic-check.sh").toString().replace(/^file:\/\//, ""))]
                stdout: SplitParser {
                    onRead: line => { if (line === "speak" || line === "play") page.check = line; else if (line === "done") page.check = ""; }
                }
                onExited: code => page.check = code === 3 ? "failed" : ""
            }
        }
    }

    // Sounds to work or sleep to; they go on after the sheet closes.
    Card {
        visible: page.ambience !== null
        Item {
            width: parent.width
            height: around.implicitHeight
            Eyebrow { id: around; anchors.left: parent.left; pal: page.pal; k: page.k; text: L.t("AMBIENCE") }
            Eyebrow {
                anchors.right: parent.right
                visible: page.sounds.length > 1
                pal: page.pal; k: page.k
                text: L.t("STOP ALL")
                color: stopArea.containsMouse ? page.pal.ink : page.pal.inkMuted
                MouseArea {
                    id: stopArea
                    anchors { fill: parent; margins: -page.px(6) }
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: page.ambience.stop()
                }
            }
        }
        Grid {
            id: scenes
            width: parent.width
            columns: 4
            spacing: page.px(6)
            Repeater {
                model: page.ambience ? page.ambience.kinds : []
                Tile {
                    required property string modelData
                    width: Math.floor((scenes.width - 3 * scenes.spacing) / 4)
                    on: page.sounds.indexOf(modelData) >= 0
                    icon: page.scene[modelData].icon
                    label: page.scene[modelData].label
                    onUsed: page.ambience.toggle(modelData)
                }
            }
        }
        // A level for each one that plays.
        Repeater {
            model: page.sounds
            LevelRow {
                required property string modelData
                readonly property var stream: page.ambience.streamOf(modelData)
                visible: stream !== null && !!stream.audio
                height: page.px(34)
                pal: page.pal
                k: page.k
                arrowRoom: true
                icon: page.scene[modelData].icon
                glyphIsButton: true
                level: stream && stream.audio ? Math.max(0, Math.min(1, stream.audio.volume)) : 0
                readout: Math.round(level * 100) + "%"
                onMoved: v => Shell.Audio.setNodeVolume(stream, v)
                onGlyphClicked: page.ambience.toggle(modelData)
            }
        }
        Text {
            visible: page.ambience !== null && page.ambience.failed
            width: parent.width
            text: L.t("The sound could not be played.")
            color: page.pal.urgent
            font.family: page.pal.text
            font.pixelSize: page.px(12)
        }
    }
    readonly property var sounds: ambience ? ambience.playing : []
    readonly property var scene: ({
        rain: { icon: "rainy", label: L.t("Rain") },
        storm: { icon: "thunderstorm", label: L.t("Storm") },
        stream: { icon: "water", label: L.t("Stream") },
        waves: { icon: "waves", label: L.t("Waves") },
        fire: { icon: "fireplace", label: L.t("Fireplace") },
        wind: { icon: "air", label: L.t("Wind") },
        birds: { icon: "raven", label: L.t("Birds") },
        night: { icon: "bedtime", label: L.t("Night") }
    })

    Card {
        AppVolumes { pal: page.pal; k: page.k }
    }
}
