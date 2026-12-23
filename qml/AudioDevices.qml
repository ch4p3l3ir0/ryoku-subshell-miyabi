pragma ComponentBehavior: Bound

import shell.barkit as Style
import QtQuick
import shell.services as Shell

// The speakers or microphones to choose from, under a level row. A click makes
// that device the system's default. Closed, it takes no room.
Column {
    id: root

    required property var pal
    property real k: 1
    property bool input: false
    property bool open: false

    readonly property var current: input ? Shell.Audio.source : Shell.Audio.sink
    readonly property var devices: (input ? Shell.Audio.inputs : Shell.Audio.outputs).filter(Shell.Audio.alive)

    function px(v) { return Math.round(v * root.k) }

    // "MCHOSE V9 PRO Analog Stereo" -> "MCHOSE V9 PRO": the channel layout tells
    // two devices apart only when their names are otherwise the same.
    function plain(label) {
        return label.replace(/\s+(Est[ée]reo anal[óo]gico|Est[ée]reo digital.*|Analog Stereo|Digital Stereo.*|Mono)$/i, "");
    }
    function nameOf(node) {
        if (!node) return "";
        // A monitor's own name ("LG ULTRAGEAR") is its nickname; the description
        // is the graphics card's audio chip.
        if (Shell.Audio.nodeIcon(node) === "monitor" && node.nickname) return node.nickname;
        const full = Shell.Audio.nodeLabel(node);
        const short = root.plain(full);
        const twins = root.devices.filter(d => root.plain(Shell.Audio.nodeLabel(d)) === short).length;
        return twins > 1 || short.length === 0 ? full : short;
    }

    width: parent ? parent.width : 100
    visible: open
    spacing: px(2)

    Repeater {
        model: root.open ? root.devices : []
        Style.StyleRect {
            id: row
            required property var modelData
            readonly property bool on: !!root.current && root.current.name === modelData.name
            width: root.width
            height: root.px(30)
            radius: root.px(root.pal.radiusS + 2)
            color: on ? root.pal.sealTint : (area.pressed ? root.pal.press : (area.containsMouse ? root.pal.hover : "transparent"))
            Behavior on color { enabled: root.pal.animate; ColorAnimation { duration: 120 } }
            Style.MaterialIcon {
                id: kind
                anchors { left: parent.left; leftMargin: root.px(8); verticalCenter: parent.verticalCenter }
                text: Shell.Audio.nodeIcon(row.modelData)
                fill: row.on ? 1 : 0
                color: row.on ? root.pal.ink : root.pal.inkMuted
                font.pixelSize: root.px(16)
            }
            Text {
                anchors { left: kind.right; leftMargin: root.px(9); right: tick.left; rightMargin: root.px(6); verticalCenter: parent.verticalCenter }
                text: root.nameOf(row.modelData)
                color: row.on ? root.pal.ink : root.pal.inkMuted
                font.family: root.pal.text
                font.pixelSize: root.px(12)
                font.weight: row.on ? Font.DemiBold : Font.Normal
                elide: Text.ElideRight
            }
            Style.MaterialIcon {
                id: tick
                anchors { right: parent.right; rightMargin: root.px(8); verticalCenter: parent.verticalCenter }
                visible: row.on
                text: "check"
                color: root.pal.seal
                font.pixelSize: root.px(16)
            }
            MouseArea {
                id: area
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.input ? Shell.Audio.setInput(row.modelData) : Shell.Audio.setOutput(row.modelData)
            }
        }
    }
}
