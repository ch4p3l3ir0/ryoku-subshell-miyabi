pragma ComponentBehavior: Bound

import shell.barkit as Style
import QtQuick
import Quickshell
import Quickshell.Wayland
import shell.services as Shell
import "Lang.js" as L

// Before a recording: what to film, with which sound, and go. The choices are
// Ryoku's own recording settings, so they hold everywhere. Then it counts down
// and is gone before the first frame.
Item {
    id: root

    required property var pal
    property real k: 1
    property bool open: false
    // screen | window | region, and the seconds to wait: kept until the shell restarts
    property string area: "screen"
    property int wait: 3
    readonly property var rec: Shell.Recorder
    // the list of microphones, above the choices
    property bool mics: false
    onOpenChanged: mics = false
    readonly property bool counting: rec.countingDown && rec.countdownSec > 1

    // The desktop is asking which window (record-window.sh); nothing is filmed yet,
    // and the recorder heeds no milder signal than KILL.
    readonly property bool choosing: rec.active && rec.target === "choosing" && rec.recorderPid > 0
    readonly property string windowScript: decodeURIComponent(Qt.resolvedUrl("record-window.sh").toString().replace("file://", ""))

    function px(v) { return Math.round(v * root.k) }
    // Recording already: the same call ends it.
    function toggle() {
        if (rec.countingDown) rec.cancelCountdown();
        else if (root.choosing) Quickshell.execDetached(["kill", "-KILL", String(rec.recorderPid)]);
        else if (rec.active) rec.stop();
        else root.open = !root.open;
    }
    function go() {
        root.open = false;
        if (root.area === "screen") {
            // never less than a second, for this bar to leave the picture
            rec.startAfter(["--fullscreen"].concat(rec.recordArgs()), Math.max(1, root.wait));
            return;
        }
        if (root.area === "window") {
            Quickshell.execDetached(["bash", root.windowScript].concat(rec.recordArgs(), rec.discordMode ? ["--discord"] : []));
            return;
        }
        // Ryoku's selection waits as long as its screenshots do; lend it this
        // wait and give the old one back once something is chosen or not.
        hold.was = Shell.Capture.delay;
        hold.lent = true;
        Shell.Capture.delay = Math.max(1, root.wait);
        Shell.Capture.recordTarget(root.area, rec.recordArgs());
    }
    QtObject { id: hold; property bool lent: false; property int was: 0 }
    function giveBack() {
        if (!hold.lent || Shell.Capture.selecting !== "") return;
        hold.lent = false;
        Shell.Capture.delay = hold.was;
    }
    Connections {
        target: Shell.Capture
        function onSelectingChanged() { if (Shell.Capture.selecting === "") Qt.callLater(root.giveBack); }
    }
    Component.onDestruction: if (hold.lent) Shell.Capture.delay = hold.was

    component Key: Style.StyleRect {
        id: key
        property string icon: ""
        property string figure: ""
        property string label: ""
        property bool on: false
        signal used()
        width: Math.max(root.px(58), word.implicitWidth + root.px(16))
        height: root.px(50)
        radius: root.px(root.pal.radiusM)
        color: on ? root.pal.sealTint : (area_.pressed ? root.pal.press : (area_.containsMouse ? root.pal.hover : root.pal.raised))
        border.width: 1
        border.color: on ? root.pal.sealEdge : (area_.containsMouse ? root.pal.lineStrong : root.pal.lineSoft)
        Behavior on color { enabled: root.pal.animate; ColorAnimation { duration: 120 } }
        Column {
            anchors.centerIn: parent
            spacing: root.px(3)
            Item {
                anchors.horizontalCenter: parent.horizontalCenter
                width: root.px(24); height: root.px(20)
                MiyabiIcon {
                    anchors.centerIn: parent
                    visible: key.icon !== ""
                    text: key.icon
                    color: key.on ? root.pal.ink : root.pal.inkMuted
                    font.pixelSize: root.px(20)
                }
                Text {
                    anchors.centerIn: parent
                    visible: key.icon === ""
                    text: key.figure
                    color: root.pal.ink
                    font.family: root.pal.text; font.pixelSize: root.px(15); font.weight: Font.Medium
                }
            }
            Text {
                id: word
                visible: key.label !== ""
                anchors.horizontalCenter: parent.horizontalCenter
                text: key.label
                color: root.pal.inkMuted
                font.family: root.pal.mono; font.pixelSize: root.px(8); font.bold: true
            }
        }
        MouseArea { id: area_; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: key.used() }
    }
    component Rule: Rectangle { width: 1; height: root.px(34); anchors.verticalCenter: parent ? parent.verticalCenter : undefined; color: root.pal.line }

    LazyLoader {
        active: root.open || root.counting
        PanelWindow {
            anchors { bottom: true }
            margins.bottom: root.px(28)
            implicitWidth: frame.width + 2 * root.px(14)
            implicitHeight: frame.height + 2 * root.px(14)
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "miyabi-record"
            // a click on it gives it the keys; until then they stay where they were
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

            PopupFrame {
                id: frame
                anchors.centerIn: parent
                pal: root.pal
                k: root.k
                padding: 10
                width: (root.open ? choices.width : counting_.width) + 2 * inner
                height: root.px(50) + 2 * inner + (micList.visible ? micList.height + root.px(10) : 0)
                focus: true
                Keys.onEscapePressed: root.open ? root.open = false : root.rec.cancelCountdown()
                Keys.onReturnPressed: if (root.open) root.go()

                // Ryoku records the system's own microphone, so this picks that one.
                AudioDevices {
                    id: micList
                    pal: root.pal
                    k: root.k
                    input: true
                    open: root.open && root.mics
                    width: root.px(320)
                    x: Math.min(micKeys.x, choices.width - width)
                }

                Row {
                    id: choices
                    anchors.bottom: parent.bottom
                    visible: root.open
                    spacing: root.px(6)
                    Key { icon: "desktop_windows"; label: L.t("SCREEN"); on: root.area === "screen"; onUsed: root.area = "screen" }
                    Key { icon: "web_asset"; label: L.t("WINDOW"); on: root.area === "window"; onUsed: root.area = "window" }
                    Key { icon: "crop_free"; label: L.t("REGION"); on: root.area === "region"; onUsed: root.area = "region" }
                    Rule {}
                    Key {
                        icon: on ? "volume_up" : "volume_off"; label: L.t("SOUND"); on: root.rec.optDesktopAudio
                        onUsed: root.rec.optDesktopAudio = !root.rec.optDesktopAudio
                    }
                    Row {
                        id: micKeys
                        spacing: root.px(2)
                        Key {
                            icon: on ? "mic" : "mic_off"; label: L.t("MIC"); on: root.rec.optMic
                            onUsed: { root.rec.optMic = !root.rec.optMic; if (!root.rec.optMic) root.mics = false; }
                        }
                        Key {
                            width: root.px(24)
                            icon: root.mics ? "keyboard_arrow_down" : "keyboard_arrow_up"
                            // choosing one means wanting it
                            onUsed: { root.mics = !root.mics; if (root.mics) root.rec.optMic = true; }
                        }
                    }
                    Key {
                        icon: "arrow_selector_tool"; label: L.t("POINTER"); on: root.rec.recCursor
                        onUsed: root.rec.setSetting("cursor", !root.rec.recCursor)
                    }
                    Rule {}
                    Key {
                        figure: String(root.rec.recFps); label: "FPS"
                        onUsed: root.rec.setSetting("fps", root.rec.recFps === 60 ? 30 : 60)
                    }
                    Key {
                        // a window is chosen first, and filmed at once
                        enabled: root.area !== "window"
                        opacity: enabled ? 1 : 0.4
                        figure: root.wait + "s"; label: L.t("WAIT")
                        onUsed: root.wait = ({ 1: 3, 3: 5, 5: 10 })[root.wait] || 1
                    }
                    Rule {}
                    Style.StyleRect {
                        width: start.implicitWidth + root.px(32); height: root.px(50)
                        radius: root.px(root.pal.radiusM)
                        color: root.pal.seal
                        opacity: startArea.pressed ? 0.8 : (startArea.containsMouse ? 0.9 : 1)
                        Row {
                            id: start
                            anchors.centerIn: parent
                            spacing: root.px(8)
                            MiyabiIcon { anchors.verticalCenter: parent.verticalCenter; text: "videocam"; color: root.pal.onSeal; font.pixelSize: root.px(20) }
                            Text { anchors.verticalCenter: parent.verticalCenter; text: L.t("RECORD"); color: root.pal.onSeal; font.family: root.pal.mono; font.pixelSize: root.px(11); font.bold: true }
                        }
                        MouseArea { id: startArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.go() }
                    }
                    Key { width: root.px(36); icon: "close"; onUsed: root.open = false }
                }

                Row {
                    id: counting_
                    anchors.bottom: parent.bottom
                    visible: !root.open
                    spacing: root.px(14)
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        leftPadding: root.px(8)
                        text: L.t("Recording in")
                        color: root.pal.inkMuted
                        font.family: root.pal.text; font.pixelSize: root.px(13)
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        width: root.px(30)
                        horizontalAlignment: Text.AlignHCenter
                        text: root.rec.countdownSec
                        color: root.pal.ink
                        font.family: root.pal.display; font.pixelSize: root.px(30)
                    }
                    Key { icon: "close"; label: L.t("CANCEL"); onUsed: root.rec.cancelCountdown() }
                }
            }
        }
    }
}
