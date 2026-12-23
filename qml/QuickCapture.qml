import shell.barkit as Style
import QtQuick
import Quickshell
import shell.services as Shell
import "Lang.js" as L

// What can be taken off the screen: a picture, a recording, its text, a QR
// code, a colour. The sheet closes first, so it is not in the way.
Row {
    id: root

    required property var pal
    property real k: 1
    readonly property bool recording: Shell.Recorder.active || Shell.Recorder.countingDown
    signal done()

    function px(v) { return Math.round(v * root.k) }

    // Ryoku reads English unless told; Portuguese when its model is installed.
    readonly property string readText: "l=$(tesseract --list-langs 2>/dev/null); case \"${LC_ALL:-${LC_CTYPE:-$LANG}}\" in pt*) printf '%s\\n' \"$l\" | grep -qx por && exec ryoku-cmd-ocr --lang por;; esac; exec ryoku-cmd-ocr"
    readonly property string pickColour: decodeURIComponent(Qt.resolvedUrl("pick-colour.sh").toString().replace("file://", ""))
    function run(id) {
        const live = root.recording;
        root.done();
        if (id === "shot") Shell.Capture.shoot("region");
        else if (id === "record") {
            if (Shell.Recorder.countingDown) Shell.Recorder.cancelCountdown();
            else if (live) Shell.Recorder.stop();
            // the bar's own choices (RecordBar.qml); under another bar, straight away
            else Quickshell.execDetached(["sh", "-c", "r=$(ryoku-shell ipc call miyabi record 2>&1) && [ -z \"$r\" ] || exec ryoku-cmd-record start --fullscreen \"$@\"", "sh"].concat(Shell.Recorder.recordArgs()));
        } else if (id === "colour")
            Quickshell.execDetached(["sh", "-c", "sleep 0.35; r=$(ryoku-shell ipc call miyabi pickColour 2>&1) && [ -z \"$r\" ] || exec sh \"$@\"", "sh", root.pickColour, L.t("Colour picker"), L.t("Copied")]);
        else
            Quickshell.execDetached(["sh", "-c", "sleep 0.35; " + ({
                text: root.readText, qr: "exec ryoku-cmd-qr-scan" })[id]]);
    }

    width: parent ? parent.width : px(300)
    spacing: px(6)

    Repeater {
        model: [
            { id: "shot", icon: "screenshot_region", label: L.t("PICTURE") },
            { id: "record", icon: "videocam", label: L.t("RECORD") },
            { id: "text", icon: "document_scanner", label: L.t("TEXT") },
            { id: "qr", icon: "qr_code_scanner", label: "QR" },
            { id: "colour", icon: "colorize", label: L.t("COLOUR") }
        ]
        Style.StyleRect {
            id: btn
            required property var modelData
            readonly property bool stops: modelData.id === "record" && root.recording
            width: (root.width - root.spacing * 4) / 5
            height: root.px(50)
            radius: root.px(root.pal.radiusM)
            color: stops ? root.pal.sealTint : (area.pressed ? root.pal.press : (area.containsMouse ? root.pal.hover : root.pal.raised))
            border.width: 1
            border.color: stops ? root.pal.sealEdge : (area.containsMouse ? root.pal.lineStrong : root.pal.lineSoft)
            Behavior on color { enabled: root.pal.animate; ColorAnimation { duration: 120 } }
            Column {
                anchors.centerIn: parent
                spacing: root.px(3)
                MiyabiIcon {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: btn.stops ? "stop" : btn.modelData.icon
                    color: root.pal.ink
                    font.pixelSize: root.px(20)
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: btn.stops ? L.t("STOP") : btn.modelData.label
                    color: root.pal.inkMuted
                    font.family: root.pal.mono; font.pixelSize: root.px(8); font.bold: true
                }
            }
            MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.run(btn.modelData.id) }
        }
    }
}
