import shell.barkit as Style
import QtQuick
import "Lang.js" as L

// The countdown under the calendar: pick a time (with a note, if there is one)
// or a pomodoro; while it runs, the time left and what can be done with it.
Style.StyleRect {
    id: root

    required property var pal
    required property var timer
    property real k: 1
    readonly property bool on: timer !== null && timer.running

    function px(v) { return Math.round(v * root.k) }

    implicitHeight: px(86)
    radius: px(pal.radiusM)
    color: pal.raised
    border.width: 1
    border.color: on ? pal.sealEdge : pal.lineSoft

    component Chip: Style.StyleRect {
        id: chip
        property string text: ""
        property bool strong: false
        signal used()
        width: word.implicitWidth + root.px(20)
        height: root.px(28)
        radius: root.px(root.pal.radiusS)
        color: strong ? root.pal.sealTint : (area.pressed ? root.pal.press : (area.containsMouse ? root.pal.hover : "transparent"))
        border.width: 1
        border.color: strong ? root.pal.sealEdge : (area.containsMouse ? root.pal.lineStrong : root.pal.line)
        Text {
            id: word
            anchors.centerIn: parent
            text: chip.text
            color: root.pal.ink
            font.family: root.pal.mono
            font.pixelSize: root.px(10)
            font.weight: Font.Medium
            font.letterSpacing: 0.6
        }
        MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: chip.used() }
    }

    // Nothing running: the note, and how long.
    Column {
        visible: !root.on
        anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; margins: root.px(12) }
        spacing: root.px(9)
        Item {
            width: parent.width
            height: root.px(22)
            MiyabiIcon {
                id: icon
                anchors.verticalCenter: parent.verticalCenter
                text: "timer"
                color: root.pal.inkMuted
                font.pixelSize: root.px(17)
            }
            TextInput {
                id: note
                anchors { left: icon.right; leftMargin: root.px(8); right: parent.right; verticalCenter: parent.verticalCenter }
                color: root.pal.ink
                selectionColor: root.pal.seal
                selectedTextColor: root.pal.onSeal
                font.family: root.pal.text
                font.pixelSize: root.px(12)
                maximumLength: 80
                clip: true
                onAccepted: root.timer.start(25, note.text)
                Text {
                    visible: note.text.length === 0
                    anchors.verticalCenter: parent.verticalCenter
                    text: L.t("Remind me of… (optional)")
                    color: root.pal.inkFaint
                    font: note.font
                }
            }
        }
        Row {
            spacing: root.px(6)
            Repeater {
                model: [5, 10, 15, 25, 45, 60]
                Chip {
                    required property int modelData
                    text: modelData + "m"
                    onUsed: root.timer.start(modelData, note.text)
                }
            }
            Chip { text: "POMODORO 25/5"; strong: true; onUsed: root.timer.pomodoro() }
        }
    }

    Item {
        visible: root.on
        anchors.fill: parent
        anchors.margins: root.px(14)
        Column {
            anchors { left: parent.left; right: buttons.left; rightMargin: root.px(10); verticalCenter: parent.verticalCenter; verticalCenterOffset: -root.px(3) }
            spacing: root.px(1)
            Eyebrow { width: parent.width; pal: root.pal; k: root.k; text: root.on ? root.timer.label.toUpperCase() : "" }
            Text {
                text: root.on ? root.timer.text : ""
                color: root.on && root.timer.paused ? root.pal.inkMuted : root.pal.ink
                font.family: root.pal.display
                font.pixelSize: root.px(30)
                font.features: { "tnum": 1, "lnum": 1 }
            }
        }
        Row {
            id: buttons
            anchors { right: parent.right; verticalCenter: parent.verticalCenter; verticalCenterOffset: -root.px(3) }
            spacing: root.px(6)
            Chip { text: "+5m"; onUsed: root.timer.add(5) }
            Chip { text: root.on && root.timer.paused ? L.t("RESUME") : L.t("PAUSE"); strong: root.on && root.timer.paused; onUsed: root.timer.toggle() }
            Chip { text: L.t("STOP"); onUsed: root.timer.stop() }
        }
        Rectangle {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; bottomMargin: -root.px(5) }
            height: root.px(2)
            radius: height / 2
            color: root.pal.line
            Rectangle { width: parent.width * (root.on ? root.timer.done : 0); height: parent.height; radius: height / 2; color: root.pal.seal }
        }
    }
}
