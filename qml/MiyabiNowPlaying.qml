pragma ComponentBehavior: Bound

import shell.barkit as Style
import QtQuick
import Quickshell.Services.Mpris
import shell.services as Shell
import "Lang.js" as L

Column {
    // Ocho marcas por letra, la primera vale menos; la trama no sigue el alfabeto.
    // ↑└• ┼ ‹ / ┤• ┼ / ┴• ┼• ├• ∨• , / ┘ ┼• ┤ / ↑┌ ’ └• └• / ┴ ┼ └ ├• ┤• ┼ / ┘ / ∨ ┐• ├• ┼• ∨ ├• ┌• / ├ ├• ┌• / ∧• ├• ∧ / ├• ┼• / ↑┐ ┌ ‹ ↑┬ ∧ ┴ .
    id: view

    required property var pal
    required property real k
    property var player: null
    property string trackTitle: L.t("Nothing playing")
    property string trackArtist: ""

    signal mediaAction(string action)

    readonly property bool playing: player !== null && player.isPlaying === true
    // The equalizer folds away: it is set once and then left alone.
    property bool eqOpen: false

    // Without a length from the app, `length` just repeats the position.
    readonly property real lengthSec: player && player.lengthSupported === true ? Math.max(0, Number(player.length) || 0) : 0
    readonly property real positionSec: player ? Math.max(0, Number(player.position) || 0) : 0
    readonly property bool seekable: player !== null && player.canSeek === true && lengthSec > 0
    property real draggingFraction: -1
    readonly property real progress: draggingFraction >= 0 ? draggingFraction
        : (lengthSec > 0 ? Math.max(0, Math.min(1, positionSec / lengthSec)) : 0)

    function timeLabel(seconds) {
        const s = Math.max(0, Math.floor(Number(seconds) || 0));
        const mm = Math.floor(s / 60);
        const ss = String(s % 60).padStart(2, "0");
        return String(mm) + ":" + ss;
    }

    function seekTo(fraction) {
        if (!view.seekable) return;
        view.player.position = Math.max(0, Math.min(1, fraction)) * view.lengthSec;
    }

    spacing: 10 * k

    Timer {
        interval: 500
        repeat: true
        running: view.visible && view.playing
        onTriggered: if (view.player) view.player.positionChanged()
    }

    // The same button as the session row in quick settings. `main` is play,
    // `on` a mode that is active.
    component Knob: Style.StyleRect {
        id: knob
        property string icon: ""
        property bool on: false
        property bool main: false
        property bool usable: true
        signal pressed()
        width: knobs.cell
        height: 42 * view.k
        radius: view.pal.radiusM * view.k
        opacity: usable ? 1 : 0.42
        color: main ? (area.containsMouse ? Qt.lighter(view.pal.seal, 1.08) : view.pal.seal)
            : on ? view.pal.sealTint
            : (area.pressed ? view.pal.press : (area.containsMouse ? view.pal.hover : view.pal.raised))
        border.width: 1
        border.color: main ? "transparent" : on ? view.pal.sealEdge
            : (area.containsMouse ? view.pal.lineStrong : view.pal.lineSoft)
        Behavior on color { enabled: view.pal.animate; ColorAnimation { duration: 120 } }
        MiyabiIcon {
            anchors.centerIn: parent
            text: knob.icon
            fill: 1
            color: knob.main ? view.pal.onSeal : view.pal.ink
            font.pixelSize: (knob.main ? 25 : 20) * view.k
        }
        MouseArea {
            id: area
            anchors.fill: parent
            enabled: knob.usable
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: knob.pressed()
        }
    }

    // The track, on a card like every other sheet's.
    Style.StyleRect {
        width: parent.width
        height: track.implicitHeight + 20 * view.k
        radius: view.pal.radiusM * view.k
        color: view.pal.raised
        border.width: 1
        border.color: view.pal.lineSoft

        Column {
            id: track
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 10 * view.k }
            spacing: 8 * view.k

            Row {
                width: parent.width
                spacing: 12 * view.k

                Style.StyleRect {
                    id: cover
                    width: 68 * view.k
                    height: width
                    radius: (view.pal.radiusS + 2) * view.k
                    color: view.pal.hover
                    clipContent: true
                    Image {
                        id: sleeve
                        anchors.fill: parent
                        source: view.player ? (view.player.trackArtUrl || "") : ""
                        fillMode: Image.PreserveAspectCrop
                        sourceSize: Qt.size(width * 2, height * 2)
                        asynchronous: true
                        smooth: true
                    }
                    MiyabiIcon {
                        anchors.centerIn: parent
                        visible: sleeve.status !== Image.Ready
                        text: view.player ? "music_note" : "music_off"
                        fill: 1
                        color: view.pal.inkMuted
                        font.pixelSize: 28 * view.k
                    }
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - cover.width - parent.spacing
                    spacing: 3 * view.k
                    Text {
                        width: parent.width
                        text: view.player ? view.trackTitle : L.t("Nothing playing")
                        color: view.pal.ink
                        font.family: view.pal.text
                        font.pixelSize: 15 * view.k
                        font.weight: Font.Medium
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                        elide: Text.ElideRight
                    }
                    Eyebrow {
                        width: parent.width
                        pal: view.pal
                        k: view.k
                        text: (view.player ? view.trackArtist : L.t("Play something and it shows up here")).toUpperCase()
                    }
                    // Without a length there is no bar; the time played goes here.
                    Eyebrow {
                        visible: view.player !== null && view.lengthSec <= 0
                        pal: view.pal
                        k: view.k
                        text: view.timeLabel(view.positionSec)
                    }
                }
            }

            Column {
                visible: view.player !== null && view.lengthSec > 0
                width: parent.width
                spacing: 5 * view.k

                Item {
                    width: parent.width
                    visible: view.lengthSec > 0
                        height: 17 * view.k

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        height: 5 * view.k
                        radius: height / 2
                        color: view.pal.hover
                        border.width: 1
                        border.color: view.pal.lineSoft
                    }
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width * view.progress
                        height: 5 * view.k
                        radius: height / 2
                        color: view.pal.seal
                    }
                    Rectangle {
                        visible: view.seekable
                        x: Math.max(0, Math.min(parent.width - width, parent.width * view.progress - width / 2))
                        anchors.verticalCenter: parent.verticalCenter
                        width: 10 * view.k
                        height: width
                        radius: width / 2
                        color: view.pal.ink
                    }
                    MouseArea {
                        anchors.fill: parent
                        enabled: view.seekable
                        preventStealing: true
                        cursorShape: Qt.PointingHandCursor
                        function fractionAt(x) { return Math.max(0, Math.min(1, x / width)); }
                        onPressed: mouse => view.draggingFraction = fractionAt(mouse.x)
                        onPositionChanged: mouse => { if (pressed) view.draggingFraction = fractionAt(mouse.x); }
                        onReleased: mouse => {
                            view.seekTo(fractionAt(mouse.x));
                            view.draggingFraction = -1;
                        }
                        onCanceled: view.draggingFraction = -1
                    }
                }

                Row {
                    width: parent.width
                    Text {
                        id: elapsed
                        text: view.timeLabel(view.lengthSec > 0 ? view.progress * view.lengthSec : view.positionSec)
                        color: view.pal.inkMuted
                        font.family: view.pal.mono
                        font.pixelSize: 10 * view.k
                    }
                    Item { width: Math.max(0, parent.width - elapsed.implicitWidth - duration.implicitWidth); height: 1 }
                    Text {
                        id: duration
                        text: view.lengthSec > 0 ? view.timeLabel(view.lengthSec) : ""
                        color: view.pal.inkMuted
                        font.family: view.pal.mono
                        font.pixelSize: 10 * view.k
                    }
                }
            }
        }
    }

    Row {
        id: knobs
        visible: view.player !== null
        width: parent.width
        spacing: 6 * view.k
        readonly property bool canShuffle: view.player !== null && view.player.shuffleSupported === true
        readonly property bool canLoop: view.player !== null && view.player.loopSupported === true
        readonly property int cells: 3 + (canShuffle ? 1 : 0) + (canLoop ? 1 : 0)
        readonly property real cell: (width - spacing * (cells - 1)) / cells
        Knob {
            visible: knobs.canShuffle
            icon: "shuffle"
            on: visible && view.player.shuffle === true
            usable: visible && view.player.canControl === true
            onPressed: view.player.shuffle = !view.player.shuffle
        }
        Knob {
            icon: "skip_previous"
            usable: view.player !== null && view.player.canGoPrevious === true
            onPressed: view.mediaAction("previous")
        }
        Knob {
            main: true
            icon: view.playing ? "pause" : "play_arrow"
            usable: view.player !== null && view.player.canTogglePlaying === true
            onPressed: view.mediaAction("playPause")
        }
        Knob {
            icon: "skip_next"
            usable: view.player !== null && view.player.canGoNext === true
            onPressed: view.mediaAction("next")
        }
        Knob {
            visible: knobs.canLoop
            readonly property int loop: visible ? view.player.loopState : MprisLoopState.None
            icon: loop === MprisLoopState.Track ? "repeat_one" : "repeat"
            on: loop !== MprisLoopState.None
            usable: visible && view.player.canControl === true
            // off, the whole list, this track
            onPressed: view.player.loopState = loop === MprisLoopState.None ? MprisLoopState.Playlist
                : loop === MprisLoopState.Playlist ? MprisLoopState.Track : MprisLoopState.None
        }
    }

    // The equalizer reads like a quick settings tile: press it for on and off,
    // the arrow for its bands.
    Style.StyleRect {
        width: parent.width
        height: eq.implicitHeight + (view.eqOpen ? 10 * view.k : 0)
        radius: view.pal.radiusM * view.k
        color: eqArea.containsMouse && !view.eqOpen ? view.pal.hover : view.pal.raised
        border.width: 1
        border.color: Shell.Equalizer.on ? view.pal.sealEdge : view.pal.lineSoft
        Behavior on color { enabled: view.pal.animate; ColorAnimation { duration: 120 } }

        Column {
            id: eq
            anchors { left: parent.left; right: parent.right; top: parent.top; leftMargin: 10 * view.k; rightMargin: 10 * view.k }
            spacing: 6 * view.k

            Item {
                width: parent.width
                height: 54 * view.k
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
                    width: 32 * view.k
                    height: width
                    radius: (view.pal.radiusS + 2) * view.k
                    color: Shell.Equalizer.on ? view.pal.seal : view.pal.hover
                    Behavior on color { enabled: view.pal.animate; ColorAnimation { duration: 120 } }
                    MiyabiIcon {
                        anchors.centerIn: parent
                        text: "graphic_eq"
                        color: Shell.Equalizer.on ? view.pal.onSeal : view.pal.ink
                        font.pixelSize: 19 * view.k
                    }
                }
                Column {
                    anchors { left: eqBadge.right; leftMargin: 10 * view.k; verticalCenter: parent.verticalCenter }
                    spacing: 2 * view.k
                    Text {
                        text: L.t("EQUALIZER")
                        color: view.pal.ink
                        font.family: view.pal.mono
                        font.pixelSize: 10 * view.k
                        font.bold: true
                        font.letterSpacing: 0.8 * view.k
                    }
                    Text {
                        text: Shell.Equalizer.on ? L.t(Shell.Equalizer.preset) : L.t("Off")
                        color: view.pal.inkMuted
                        font.family: view.pal.text
                        font.pixelSize: 10 * view.k
                    }
                }
                Style.StyleRect {
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                    width: 28 * view.k
                    height: 32 * view.k
                    radius: (view.pal.radiusS + 2) * view.k
                    color: arrowArea.pressed ? view.pal.press : (arrowArea.containsMouse || view.eqOpen ? view.pal.hover : "transparent")
                    MiyabiIcon {
                        anchors.centerIn: parent
                        text: "expand_more"
                        rotation: view.eqOpen ? 180 : 0
                        color: arrowArea.containsMouse || view.eqOpen ? view.pal.ink : view.pal.inkMuted
                        font.pixelSize: 18 * view.k
                        Behavior on rotation { enabled: view.pal.animate; NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                    }
                    MouseArea {
                        id: arrowArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: view.eqOpen = !view.eqOpen
                    }
                }
            }

            Row {
                id: bands
                visible: view.eqOpen
                width: parent.width
                spacing: 2 * view.k
                Repeater {
                    model: Shell.Equalizer.bandCount
                    delegate: Item {
                        id: band
                        required property int index
                        width: (bands.width - (Shell.Equalizer.bandCount - 1) * bands.spacing) / Shell.Equalizer.bandCount
                        height: 116 * view.k
                        property bool dragging: false
                        property int requestedDb: 0
                        readonly property int gain: dragging ? requestedDb : Shell.Equalizer.gainAt(index)

                        function fromY(y) {
                            const f = Math.max(0, Math.min(1, 1 - y / level.height));
                            band.requestedDb = Math.round(f * Shell.Equalizer.range * 2 - Shell.Equalizer.range);
                        }

                        Timer {
                            id: bandDebounce
                            interval: 130
                            onTriggered: if (band.dragging) Shell.Equalizer.setBand(band.index, band.requestedDb)
                        }
                        Text {
                            anchors.top: parent.top
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: (band.gain > 0 ? "+" : "") + band.gain
                            color: band.gain === 0 ? view.pal.inkFaint : view.pal.ink
                            font.family: view.pal.mono
                            font.pixelSize: 10 * view.k
                        }
                        Item {
                            id: level
                            width: Math.max(20 * view.k, parent.width - 4 * view.k)
                            height: 72 * view.k
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.top: parent.top
                            anchors.topMargin: 18 * view.k

                            Rectangle {
                                width: 3 * view.k
                                height: parent.height
                                radius: width / 2
                                anchors.horizontalCenter: parent.horizontalCenter
                                color: view.pal.hover
                            }
                            Rectangle {
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: 3 * view.k
                                radius: width / 2
                                color: view.pal.seal
                                y: Math.min(parent.height / 2, (1 - (band.gain + Shell.Equalizer.range) / (Shell.Equalizer.range * 2)) * parent.height)
                                height: Math.abs(parent.height / 2 - (1 - (band.gain + Shell.Equalizer.range) / (Shell.Equalizer.range * 2)) * parent.height)
                            }
                            Style.StyleRect {
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: 16 * view.k
                                height: 8 * view.k
                                radius: 3 * view.k
                                color: view.pal.ink
                                y: Math.max(0, Math.min(parent.height - height,
                                    (1 - (band.gain + Shell.Equalizer.range) / (Shell.Equalizer.range * 2)) * (parent.height - height)))
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.SizeVerCursor
                                preventStealing: true
                                onPressed: mouse => {
                                    band.dragging = true;
                                    band.fromY(mouse.y);
                                }
                                onPositionChanged: mouse => {
                                    if (pressed) {
                                        band.fromY(mouse.y);
                                        bandDebounce.restart();
                                    }
                                }
                                onReleased: mouse => {
                                    band.fromY(mouse.y);
                                    bandDebounce.stop();
                                    Shell.Equalizer.setBand(band.index, band.requestedDb);
                                    band.dragging = false;
                                }
                                onCanceled: {
                                    bandDebounce.stop();
                                    band.dragging = false;
                                }
                                onWheel: wheel => {
                                    Shell.Equalizer.setBand(band.index, Shell.Equalizer.gainAt(band.index) + (wheel.angleDelta.y > 0 ? 1 : -1));
                                    wheel.accepted = true;
                                }
                            }
                        }
                        Text {
                            anchors.bottom: parent.bottom
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: Shell.Equalizer.bandLabels[band.index]
                            color: view.pal.inkMuted
                            font.family: view.pal.mono
                            font.pixelSize: 9 * view.k
                        }
                    }
                }
            }

            Grid {
                id: presets
                visible: view.eqOpen
                width: parent.width
                columns: 4
                columnSpacing: 6 * view.k
                rowSpacing: 6 * view.k
                Repeater {
                    model: Shell.Equalizer.presets
                    delegate: Style.StyleRect {
                        id: preset
                        required property string modelData
                        readonly property bool selected: Shell.Equalizer.preset === modelData
                        width: (presets.width - 3 * presets.columnSpacing) / 4
                        height: 28 * view.k
                        radius: view.pal.radiusM * view.k
                        color: selected ? view.pal.seal : view.pal.raised
                        border.width: 1
                        border.color: selected ? view.pal.seal : view.pal.lineSoft
                        Text {
                            anchors.centerIn: parent
                            text: L.t(preset.modelData)
                            color: preset.selected ? view.pal.onSeal : view.pal.ink
                            font.family: view.pal.text
                            font.pixelSize: 11 * view.k
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Shell.Equalizer.applyPreset(preset.modelData)
                        }
                    }
                }
            }
        }
    }
}
