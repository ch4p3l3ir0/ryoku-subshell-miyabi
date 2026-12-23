pragma ComponentBehavior: Bound

import shell.barkit as Style
import QtQuick
import Quickshell
import shell.services as Shell
import "Lang.js" as L

/*
 * The quick settings menu: everyday desktop controls in one small sheet.
 *
 * Pure QtQuick, like BarSurface: plain data in, signals out (Scene.qml feeds it
 * live system state and applies each change straight away). A control is drawn
 * only when it is switched on in the hub (`hiddenKey` lists the ones that are
 * off) and the machine actually has the thing behind it: its data is null
 * otherwise (no backlight on a desktop, no Bluetooth adapter, no microphone), so
 * nothing in here is ever a dead control.
 *
 *   volume      slider + mute        { percent, level, muted }
 *   brightness  slider               { percent }
 *   wifi        tile                 { on, name }
 *   bluetooth   tile                 { on, name }
 *   mic         tile                 { muted }
 *   awake       tile                 keepAwake
 *
 * It follows the strip's paper-and-ink look (MiyabiPalette) and shares PopupHeader,
 * LevelRow and PaperButton with the other sheets. It is for everyday controls; configuring Miyabi itself stays in
 * the hub.
 */
Item {
    id: root

    required property var pal
    // The screen's UI scale (what the other pop-up sheets use), not the bar size.
    property real k: 1
    property string hiddenKey: ""

    property var volume: null
    property var brightness: null
    property var wifi: null
    property var bluetooth: null
    property var mic: null
    property bool keepAwake: false

    signal volumeSet(real level)
    signal volumeMute()
    signal brightnessSet(real percent)
    signal wifiToggle()
    signal bluetoothToggle()
    signal micToggle()
    signal awakeToggle()
    // A session button or Settings was used: the host closes the sheet.
    signal sessionUsed()
    // False while the host keeps the sheet loaded but hidden; stops the monitors.
    property bool live: true

    function px(v) { return Math.round(v * root.k) }

    readonly property var off: hiddenKey.length ? hiddenKey.split(",") : []
    function wants(id) { return root.off.indexOf(id) < 0; }

    readonly property bool showVolume: wants("volume") && volume !== null
    readonly property bool showBrightness: wants("brightness") && brightness !== null
    readonly property bool showWifi: wants("wifi") && wifi !== null
    readonly property bool showBluetooth: wants("bluetooth") && bluetooth !== null
    readonly property bool showMic: wants("mic") && mic !== null
    readonly property bool showAwake: wants("awake")
    // Microphone level and external monitors come straight from Ryoku's services.
    readonly property var source: Shell.Audio.source && Shell.Audio.source.audio ? Shell.Audio.source : null
    // Which device list is open: "", "output" or "input"; one at a time.
    property string deviceList: ""
    onLiveChanged: if (!live) deviceList = ""
    readonly property bool showMicLevel: wants("mic") && source !== null
    readonly property bool showMonitors: wants("brightness") && monitorRows.monitors.length > 0
    readonly property bool anySlider: showVolume || showBrightness || showMicLevel || showMonitors
    readonly property bool anyTile: showWifi || showBluetooth || showMic || showAwake
        || wants("night") || wants("dnd") || wants("game") || wants("focus")

    width: parent ? parent.width : px(300)
    implicitHeight: column.implicitHeight

    Column {
        id: column
        width: parent.width
        spacing: root.px(14)

        PopupHeader {
            pal: root.pal
            k: root.k
            icon: "tune"
            title: L.t("Quick settings")
            eyebrow: L.t("MIYABI · EVERYDAY CONTROLS")
            closable: false
            actionIcon: root.wants("settings") ? "settings" : ""
            onActionClicked: { Quickshell.execDetached(["ryoku-shell", "settings"]); root.sessionUsed(); }
        }

        QuickVitals {
            visible: root.wants("vitals")
            pal: root.pal
            k: root.k
            live: root.live && root.wants("vitals")
        }

        QuickAiUsage {
            visible: root.wants("ai") && available
            pal: root.pal
            k: root.k
            live: root.live && root.wants("ai")
        }

        // Levels sit together on one raised card.
        Style.StyleRect {
            visible: root.anySlider
            width: parent.width
            implicitHeight: levels.implicitHeight + 2 * root.px(10)
            height: implicitHeight
            radius: root.px(root.pal.radiusM)
            color: root.pal.raised
            border.width: 1
            border.color: root.pal.lineSoft

            Column {
                id: levels
                anchors { left: parent.left; right: parent.right; top: parent.top; margins: root.px(10) }
                spacing: root.px(4)

                LevelRow {
                    pal: root.pal
                    k: root.k
                    visible: root.showVolume
                    icon: root.volume && root.volume.muted ? "volume_off" : "volume_up"
                    glyphIsButton: true
                    level: root.volume ? root.volume.level : 0
                    urgent: root.volume ? !!root.volume.muted : false
                    readout: root.volume ? (root.volume.muted ? L.t("MUTE") : root.volume.percent + "%") : ""
                    onMoved: (v) => root.volumeSet(v)
                    onGlyphClicked: root.volumeMute()
                    expandable: true
                    expanded: root.deviceList === "output"
                    onExpandClicked: root.deviceList = expanded ? "" : "output"
                }
                AudioDevices {
                    pal: root.pal
                    k: root.k
                    open: root.showVolume && root.deviceList === "output"
                }

                LevelRow {
                    pal: root.pal
                    k: root.k
                    visible: root.showMicLevel
                    readonly property bool off: root.source ? root.source.audio.muted : false
                    icon: off ? "mic_off" : "mic"
                    glyphIsButton: true
                    level: root.source ? Math.max(0, Math.min(1, root.source.audio.volume)) : 0
                    urgent: off
                    readout: off ? L.t("MUTE") : Math.round(level * 100) + "%"
                    onMoved: (v) => Shell.Audio.setNodeVolume(root.source, v)
                    onGlyphClicked: root.micToggle()
                    expandable: true
                    expanded: root.deviceList === "input"
                    onExpandClicked: root.deviceList = expanded ? "" : "input"
                }
                AudioDevices {
                    pal: root.pal
                    k: root.k
                    input: true
                    open: root.showMicLevel && root.deviceList === "input"
                }

                QuickMonitors {
                    id: monitorRows
                    visible: root.showMonitors
                    pal: root.pal
                    k: root.k
                    live: root.live && root.wants("brightness")
                }

                LevelRow {
                    pal: root.pal
                    k: root.k
                    visible: root.showBrightness
                    icon: "brightness_6"
                    arrowRoom: true
                    // Never all the way to black: 1% is the floor the slider can reach.
                    minLevel: 0.01
                    level: root.brightness ? root.brightness.percent / 100 : 0
                    readout: root.brightness ? root.brightness.percent + "%" : ""
                    onMoved: (v) => root.brightnessSet(Math.round(v * 100))
                }
            }
        }

        Flow {
            id: tiles
            visible: root.anyTile
            width: parent.width
            spacing: root.px(8)
            readonly property real cell: Math.floor((width - spacing) / 2)

            PaperButton {
                visible: root.showWifi
                pal: root.pal
                uiScale: root.k
                width: tiles.cell
                icon: "wifi"
                label: "WI-FI"
                detail: root.wifi ? (root.wifi.on ? (root.wifi.name || L.t("On")) : L.t("Off")) : ""
                selected: root.wifi ? root.wifi.on : false
                onActivated: root.wifiToggle()
            }
            PaperButton {
                visible: root.showBluetooth
                pal: root.pal
                uiScale: root.k
                width: tiles.cell
                icon: "bluetooth"
                label: "BLUETOOTH"
                detail: root.bluetooth ? (root.bluetooth.on ? (root.bluetooth.name || L.t("On")) : L.t("Off")) : ""
                selected: root.bluetooth ? root.bluetooth.on : false
                onActivated: root.bluetoothToggle()
            }
            PaperButton {
                visible: root.showMic
                pal: root.pal
                uiScale: root.k
                width: tiles.cell
                icon: root.mic && root.mic.muted ? "mic_off" : "mic"
                label: L.t("MICROPHONE")
                detail: root.mic ? (root.mic.muted ? L.t("Muted") : L.t("Live")) : ""
                selected: root.mic ? !root.mic.muted : false
                onActivated: root.micToggle()
            }
            PaperButton {
                visible: root.showAwake
                pal: root.pal
                uiScale: root.k
                width: tiles.cell
                icon: "coffee"
                label: L.t("STAY AWAKE")
                detail: root.keepAwake ? L.t("On") : L.t("Off")
                selected: root.keepAwake
                onActivated: root.awakeToggle()
            }
            PaperButton {
                visible: root.wants("night")
                pal: root.pal
                uiScale: root.k
                width: tiles.cell
                icon: "nightlight"
                label: L.t("NIGHT LIGHT")
                detail: Shell.Toggles.nightOn ? L.t("On") : L.t("Off")
                selected: Shell.Toggles.nightOn
                onActivated: Shell.Toggles.toggleNight()
            }
            PaperButton {
                visible: root.wants("dnd")
                pal: root.pal
                uiScale: root.k
                width: tiles.cell
                icon: Shell.Toggles.dnd ? "notifications_off" : "notifications"
                label: L.t("SILENCE")
                detail: Shell.Toggles.dnd ? L.t("On") : L.t("Off")
                selected: Shell.Toggles.dnd
                onActivated: Shell.Toggles.toggleDnd()
            }
            PaperButton {
                visible: root.wants("game")
                pal: root.pal
                uiScale: root.k
                width: tiles.cell
                icon: "sports_esports"
                label: L.t("GAME MODE")
                detail: Shell.Toggles.gameMode ? L.t("On") : L.t("Off")
                selected: Shell.Toggles.gameMode
                onActivated: Shell.Toggles.toggleGame()
            }
            QuickFocus {
                visible: root.wants("focus")
                pal: root.pal
                uiScale: root.k
                width: tiles.cell
                live: root.live && root.wants("focus")
            }
        }

        QuickCapture {
            visible: root.wants("capture")
            pal: root.pal
            k: root.k
            onDone: root.sessionUsed()
        }

        QuickPower {
            visible: root.wants("power") && available
            pal: root.pal
            k: root.k
        }

        QuickSession {
            visible: root.wants("session")
            pal: root.pal
            k: root.k
            onDone: root.sessionUsed()
        }

        Text {
            visible: !root.anySlider && !root.anyTile && !root.wants("vitals") && !root.wants("power") && !root.wants("session")
            width: parent.width
            text: L.t("Nothing to show. Turn controls on under Quick settings in Miyabi's hub.")
            color: root.pal.inkMuted
            font.family: root.pal.text
            font.pixelSize: root.px(12)
            wrapMode: Text.WordWrap
        }
    }
}
