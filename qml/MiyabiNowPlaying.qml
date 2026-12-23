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

    spacing: 14 * k

    Timer {
        interval: 500
        repeat: true
        running: view.visible && view.playing
        onTriggered: if (view.player) view.player.positionChanged()
    }

    // An icon button. `on` marks a mode that is active; `main` is the play button.
    component Knob: Rectangle {
        id: knob
        property string icon: ""
        property bool on: false
        property bool main: false
        property bool usable: true
        signal pressed()
        width: (main ? 52 : 36) * view.k
        height: width
        radius: main ? width / 2 : view.pal.radiusM * view.k
        opacity: usable ? 1 : 0.35
        color: main ? (area.containsMouse ? Qt.lighter(view.pal.seal, 1.08) : view.pal.seal)
            : (area.pressed ? view.pal.press : (area.containsMouse ? view.pal.hover : "transparent"))
        scale: area.pressed ? 0.94 : 1
        Behavior on color { enabled: view.pal.animate; ColorAnimation { duration: 110 } }
        Behavior on scale { enabled: view.pal.animate; NumberAnimation { duration: 90 } }
        Style.MaterialIcon {
            anchors.centerIn: parent
            text: knob.icon
            fill: 1
            // the default outlines overlap visibly at this size
            renderType: Text.NativeRendering
            color: knob.main ? view.pal.onSeal : (knob.on ? view.pal.seal : (area.containsMouse ? view.pal.ink : view.pal.inkMuted))
            font.pixelSize: (knob.main ? 30 : 22) * view.k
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

    Row {
        width: parent.width
        spacing: 14 * view.k

        Style.StyleRect {
            id: cover
            width: 96 * view.k
            height: width
            radius: view.pal.radiusM * view.k
            color: view.pal.raised
            border.width: 1
            border.color: view.pal.lineSoft
            clip: true
            Image {
                id: sleeve
                anchors.fill: parent
                anchors.margins: 1
                source: view.player ? (view.player.trackArtUrl || "") : ""
                fillMode: Image.PreserveAspectCrop
                sourceSize: Qt.size(width * 2, height * 2)
                asynchronous: true
                smooth: true
            }
            Style.MaterialIcon {
                anchors.centerIn: parent
                visible: sleeve.status !== Image.Ready
                text: view.player ? "music_note" : "music_off"
                fill: 1
                color: view.pal.inkFaint
                font.pixelSize: 38 * view.k
            }
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - cover.width - parent.spacing
            spacing: 4 * view.k
            Text {
                width: parent.width
                text: view.player ? view.trackTitle : L.t("Nothing playing")
                color: view.pal.ink
                font.family: view.pal.display
                font.pixelSize: 20 * view.k
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }
            Text {
                width: parent.width
                visible: text.length > 0
                text: view.player ? view.trackArtist : L.t("Play something and it shows up here")
                color: view.pal.inkMuted
                font.family: view.pal.text
                font.pixelSize: 12 * view.k
                elide: Text.ElideRight
            }
        }
    }

    Column {
        visible: view.player !== null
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

    Row {
        visible: view.player !== null
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 10 * view.k
        Knob {
            anchors.verticalCenter: parent.verticalCenter
            visible: view.player !== null && view.player.shuffleSupported === true
            icon: "shuffle"
            on: visible && view.player.shuffle === true
            usable: visible && view.player.canControl === true
            onPressed: view.player.shuffle = !view.player.shuffle
        }
        Knob {
            anchors.verticalCenter: parent.verticalCenter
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
            anchors.verticalCenter: parent.verticalCenter
            icon: "skip_next"
            usable: view.player !== null && view.player.canGoNext === true
            onPressed: view.mediaAction("next")
        }
        Knob {
            anchors.verticalCenter: parent.verticalCenter
            visible: view.player !== null && view.player.loopSupported === true
            readonly property int loop: visible ? view.player.loopState : MprisLoopState.None
            icon: loop === MprisLoopState.Track ? "repeat_one" : "repeat"
            on: loop !== MprisLoopState.None
            usable: visible && view.player.canControl === true
            // off, the whole list, this track
            onPressed: view.player.loopState = loop === MprisLoopState.None ? MprisLoopState.Playlist
                : loop === MprisLoopState.Playlist ? MprisLoopState.Track : MprisLoopState.None
        }
    }

    Style.StyleRect {
        width: parent.width
        height: eq.implicitHeight + 16 * view.k
        radius: view.pal.radiusM * view.k
        color: view.pal.raised
        border.width: 1
        border.color: view.pal.lineSoft

        Column {
            id: eq
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 8 * view.k }
            spacing: 10 * view.k

            Item {
                width: parent.width
                height: 32 * view.k
                MouseArea {
                    id: eqArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: view.eqOpen = !view.eqOpen
                }
                Style.MaterialIcon {
                    id: eqIcon
                    anchors { left: parent.left; leftMargin: 6 * view.k; verticalCenter: parent.verticalCenter }
                    text: "graphic_eq"
                    color: Shell.Equalizer.on ? view.pal.seal : view.pal.inkMuted
                    font.pixelSize: 19 * view.k
                }
                Text {
                    anchors { left: eqIcon.right; leftMargin: 9 * view.k; verticalCenter: parent.verticalCenter }
                    text: L.t("Equalizer") + "  <font color='" + String(view.pal.inkMuted) + "'>"
                        + (Shell.Equalizer.on ? L.t(Shell.Equalizer.preset) : L.t("Off")) + "</font>"
                    textFormat: Text.StyledText
                    color: view.pal.ink
                    font.family: view.pal.text
                    font.pixelSize: 13 * view.k
                }
                Style.StyleRect {
                    id: toggle
                    anchors { right: eqArrow.left; rightMargin: 8 * view.k; verticalCenter: parent.verticalCenter }
                    width: 36 * view.k
                    height: 20 * view.k
                    radius: height / 2
                    color: Shell.Equalizer.on ? view.pal.seal : view.pal.press
                    Behavior on color { enabled: view.pal.animate; ColorAnimation { duration: 140 } }
                    Rectangle {
                        width: 14 * view.k
                        height: width
                        radius: width / 2
                        anchors.verticalCenter: parent.verticalCenter
                        x: Shell.Equalizer.on ? parent.width - width - 3 * view.k : 3 * view.k
                        color: Shell.Equalizer.on ? view.pal.onSeal : view.pal.inkMuted
                        Behavior on x { enabled: view.pal.animate; NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                    }
                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -5 * view.k
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Shell.Equalizer.setOn(!Shell.Equalizer.on)
                    }
                }
                Style.MaterialIcon {
                    id: eqArrow
                    anchors { right: parent.right; rightMargin: 4 * view.k; verticalCenter: parent.verticalCenter }
                    text: "expand_more"
                    rotation: view.eqOpen ? 180 : 0
                    color: eqArea.containsMouse || view.eqOpen ? view.pal.ink : view.pal.inkMuted
                    font.pixelSize: 20 * view.k
                    Behavior on rotation { enabled: view.pal.animate; NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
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
