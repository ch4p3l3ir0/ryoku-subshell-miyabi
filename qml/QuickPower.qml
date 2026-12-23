import shell.barkit as Style
import QtQuick
import shell.services as Shell
import "Lang.js" as L

// Power mode: one track with a marker that slides to the chosen mode and takes
// its colour, so a change is seen as well as made.
Style.StyleRect {
    id: root

    required property var pal
    property real k: 1
    readonly property bool available: Shell.PowerProfiles.profiles.length > 1
    readonly property var modes: [
        { id: "power-saver", icon: "eco", label: L.t("Saver"), note: L.t("Quiet and cool"), tint: "#8fc79a" },
        { id: "balanced", icon: "balance", label: L.t("Balanced"), note: L.t("Everyday use"), tint: String(pal.seal) },
        { id: "performance", icon: "bolt", label: L.t("Performance"), note: L.t("Full speed"), tint: "#f0a35e" }
    ].filter(m => Shell.PowerProfiles.profiles.includes(m.id))

    // The marker moves on the click; the service's answer then confirms it (or
    // brings it back, if the change was refused).
    property string asked: ""
    readonly property string current: asked.length > 0 ? asked : Shell.PowerProfiles.profile
    readonly property int at: Math.max(0, modes.findIndex(m => m.id === current))
    readonly property var mode: modes[at] || ({ note: "", tint: String(pal.seal) })
    Timer { id: settle; interval: 1500; onTriggered: root.asked = "" }

    function px(v) { return Math.round(v * root.k) }

    width: parent ? parent.width : px(300)
    implicitHeight: px(94)
    height: implicitHeight
    radius: px(pal.radiusM)
    color: pal.raised
    border.width: 1
    border.color: pal.lineSoft

    Eyebrow {
        id: title
        anchors { left: parent.left; top: parent.top; margins: root.px(10) }
        pal: root.pal; k: root.k
        text: L.t("POWER MODE")
    }
    Text {
        anchors { right: parent.right; rightMargin: root.px(10); baseline: title.baseline }
        text: root.mode.note
        color: root.mode.tint
        font.family: root.pal.text
        font.pixelSize: root.px(11)
        Behavior on color { enabled: root.pal.animate; ColorAnimation { duration: 260 } }
    }

    Style.StyleRect {
        id: track
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: root.px(8) }
        height: root.px(54)
        radius: root.px(root.pal.radiusM)
        color: root.pal.hover
        readonly property real cell: width / Math.max(1, root.modes.length)

        Style.StyleRect {
            id: marker
            readonly property real pad: root.px(3)
            x: root.at * track.cell + pad
            y: pad
            width: track.cell - pad * 2
            height: track.height - pad * 2
            radius: Math.max(0, track.radius - pad)
            color: root.mode.tint
            Behavior on x { enabled: root.pal.animate; NumberAnimation { duration: 320; easing.type: Easing.OutBack; easing.overshoot: 1.1 } }
            Behavior on color { enabled: root.pal.animate; ColorAnimation { duration: 260 } }
        }

        Repeater {
            model: root.modes.length
            Item {
                id: seg
                required property int index
                readonly property var m: root.modes[index] || ({ icon: "", label: "", id: "" })
                readonly property bool on: index === root.at
                readonly property color ink: on ? "#14161c" : (area.containsMouse ? root.pal.ink : root.pal.inkMuted)
                x: index * track.cell
                width: track.cell
                height: track.height
                onOnChanged: if (on && root.pal.animate) pop.restart()

                Column {
                    anchors.centerIn: parent
                    spacing: root.px(1)
                    Style.MaterialIcon {
                        id: mark
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: seg.m.icon
                        fill: seg.on ? 1 : 0
                        color: seg.ink
                        font.pixelSize: root.px(20)
                        SequentialAnimation {
                            id: pop
                            NumberAnimation { target: mark; property: "scale"; to: 1.28; duration: 140; easing.type: Easing.OutQuad }
                            NumberAnimation { target: mark; property: "scale"; to: 1; duration: 220; easing.type: Easing.OutBack }
                        }
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: seg.m.label
                        color: seg.ink
                        font.family: root.pal.text
                        font.pixelSize: root.px(11)
                        font.weight: seg.on ? Font.DemiBold : Font.Medium
                    }
                }
                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (seg.on) return;
                        root.asked = seg.m.id;
                        settle.restart();
                        Shell.PowerProfiles.setProfile(seg.m.id);
                    }
                }
            }
        }
    }
}
