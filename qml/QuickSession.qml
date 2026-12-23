import shell.barkit as Style
import QtQuick
import shell.services as Shell
import "Lang.js" as L

// Session buttons. Lock and sleep lose nothing, so one click does them; log
// out, restart and power off close everything and must be held until filled.
Row {
    id: root

    required property var pal
    property real k: 1
    signal done()

    function px(v) { return Math.round(v * root.k) }

    width: parent ? parent.width : px(300)
    spacing: px(6)

    Repeater {
        model: [
            { action: "lock", icon: "lock", label: L.t("LOCK"), hold: false },
            { action: "suspend", icon: "dark_mode", label: L.t("SLEEP"), hold: false },
            { action: "logout", icon: "logout", label: L.t("LOG OUT"), hold: true },
            { action: "reboot", icon: "restart_alt", label: L.t("RESTART"), hold: true },
            { action: "shutdown", icon: "power_settings_new", label: L.t("POWER OFF"), hold: true }
        ]
        Style.StyleRect {
            id: btn
            required property var modelData
            property real held: 0
            width: (root.width - root.spacing * 4) / 5
            height: root.px(50)
            radius: root.px(root.pal.radiusM)
            color: area.containsMouse ? root.pal.hover : root.pal.raised
            border.width: 1
            border.color: held > 0 ? root.pal.urgent : (area.containsMouse ? root.pal.lineStrong : root.pal.lineSoft)
            Behavior on color { enabled: root.pal.animate; ColorAnimation { duration: 120 } }

            function fire() {
                Shell.SessionActions.run(btn.modelData.action);
                root.done();
            }

            // The hold, rising from the bottom of the button.
            Style.StyleRect {
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 1 }
                height: (parent.height - 2) * btn.held
                radius: Math.min(btn.radius, height / 2)
                visible: btn.held > 0
                color: root.pal.alpha(root.pal.urgent, 0.35)
            }
            NumberAnimation {
                id: fill
                target: btn; property: "held"; from: 0; to: 1; duration: 800
                onFinished: { btn.held = 0; btn.fire(); }
            }

            Column {
                anchors.centerIn: parent
                spacing: root.px(3)
                Style.MaterialIcon {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: btn.modelData.icon
                    color: root.pal.ink
                    font.pixelSize: root.px(20)
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: btn.held > 0 ? L.t("HOLD") : btn.modelData.label
                    color: btn.held > 0 ? root.pal.ink : root.pal.inkMuted
                    font.family: root.pal.mono; font.pixelSize: root.px(8); font.bold: true
                }
            }
            MouseArea {
                id: area
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onPressed: if (btn.modelData.hold) fill.restart()
                onReleased: { fill.stop(); btn.held = 0; }
                onExited: { fill.stop(); btn.held = 0; }
                onCanceled: { fill.stop(); btn.held = 0; }
                onClicked: if (!btn.modelData.hold) btn.fire()
            }
        }
    }
}
