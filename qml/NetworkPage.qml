pragma ComponentBehavior: Bound

import shell.barkit as Style
import QtQuick
import Quickshell
import Quickshell.Io
import "NetQuality.js" as Q
import "Lang.js" as L

// The Network sheet 網: the link and its traffic, how steady it is, the DNS in
// use, and a reconnect. network.py measures only while this page exists.
Column {
    id: page

    required property var pal
    property real k: 1
    // The connection's name as the bar has it: "Wired", a Wi-Fi name, "Offline".
    property string name: ""
    property var info: null
    readonly property bool online: info !== null && info.online === true
    readonly property var verdict: Q.verdict(online ? info.router : null, online ? info.internet : null,
        online && info.type === "802-11-wireless")
    // What is being changed: a DNS choice, "reconnect", or nothing.
    property string busy: ""
    property string error: ""
    property string copied: ""
    // The connection was changed: the host reads its name again.
    signal changed()

    readonly property string helper: decodeURIComponent(Qt.resolvedUrl("network.py").toString().replace(/^file:\/\//, ""))

    function px(v) { return Math.round(v * page.k) }
    function act(what, args) {
        if (page.busy.length > 0) return;
        page.error = "";
        page.busy = what;
        actor.command = ["python3", "-B", page.helper].concat(args);
        actor.running = true;
    }
    function copy(text) {
        Quickshell.execDetached(["wl-copy", "--", text]);
        page.copied = text;
        forget.restart();
    }

    spacing: px(12)

    Timer { id: forget; interval: 1400; onTriggered: page.copied = "" }

    Process {
        command: ["python3", "-B", page.helper, "watch"]
        running: true
        stdinEnabled: true
        stdout: SplitParser {
            onRead: line => { try { page.info = JSON.parse(line); } catch (e) { /* keep the last reading */ } }
        }
    }
    Process {
        id: actor
        stdout: StdioCollector { id: answer }
        onExited: {
            let ok = false;
            try { ok = JSON.parse(answer.text).ok === true; } catch (e) { /* no answer is a failure */ }
            page.error = ok ? "" : page.busy === "reconnect" ? L.t("Could not reconnect.") : L.t("Not changed: the old servers are back.");
            page.busy = "";
            page.changed();
        }
    }

    component Card: Style.StyleRect {
        default property alias content: inside.data
        width: page.width
        height: inside.implicitHeight + page.px(24)
        radius: page.px(page.pal.radiusM)
        color: page.pal.raised
        border.width: 1
        border.color: page.pal.lineSoft
        Column {
            id: inside
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: page.px(12) }
            spacing: page.px(8)
        }
    }
    component Figure: Text {
        color: page.pal.ink
        font.family: page.pal.mono
        font.pixelSize: page.px(12)
        font.weight: Font.Medium
    }

    Card {
        Item {
            width: parent.width
            height: title.implicitHeight + label.implicitHeight + page.px(2)
            Eyebrow { id: label; width: parent.width; pal: page.pal; k: page.k; text: L.t("ACTIVE CONNECTION") }
            Rectangle {
                id: dot
                anchors { left: parent.left; verticalCenter: title.verticalCenter }
                width: page.px(9)
                height: width
                radius: width / 2
                color: page.name === "Offline" ? page.pal.urgent : page.pal.seal
            }
            Text {
                id: title
                anchors { left: dot.right; leftMargin: page.px(9); right: parent.right; bottom: parent.bottom }
                text: L.t(page.name)
                color: page.pal.ink
                font.family: page.pal.display
                font.pixelSize: page.px(22)
                elide: Text.ElideRight
            }
        }
        Text {
            visible: page.info !== null && !page.online
            width: parent.width
            text: L.t("No active connection.")
            color: page.pal.inkMuted
            font.family: page.pal.text
            font.pixelSize: page.px(12)
        }
        Row {
            visible: page.online
            width: parent.width
            Repeater {
                model: [{ icon: "arrow_downward", key: "down" }, { icon: "arrow_upward", key: "up" }]
                Row {
                    id: flow
                    required property var modelData
                    width: parent.width / 2
                    spacing: page.px(6)
                    MiyabiIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        text: flow.modelData.icon
                        color: page.pal.inkMuted
                        font.pixelSize: page.px(16)
                    }
                    Figure { anchors.verticalCenter: parent.verticalCenter; text: Q.rate(page.online ? page.info[flow.modelData.key] : null) }
                }
            }
        }
        Rectangle { visible: page.online; width: parent.width; height: 1; color: page.pal.lineSoft }
        Column {
            visible: page.online
            width: parent.width
            Repeater {
                model: [
                    { label: L.t("ADDRESS"), key: "ip" },
                    { label: L.t("ROUTER"), key: "gateway" },
                    { label: L.t("CABLE"), key: "speed" }
                ]
                Item {
                    id: fact
                    required property var modelData
                    readonly property bool plain: modelData.key === "speed"
                    readonly property var raw: page.online ? page.info[modelData.key] : ""
                    readonly property string value: !raw ? "" : plain ? Q.cable(raw) : String(raw)
                    visible: value.length > 0 && (!plain || page.info.type === "802-3-ethernet")
                    width: parent.width
                    height: page.px(24)
                    Eyebrow { anchors { left: parent.left; verticalCenter: parent.verticalCenter } pal: page.pal; k: page.k; text: fact.modelData.label }
                    MiyabiIcon {
                        id: sheet
                        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                        visible: !fact.plain
                        text: page.copied === fact.value ? "check" : "content_copy"
                        color: page.copied === fact.value ? page.pal.seal : over.containsMouse ? page.pal.ink : page.pal.inkFaint
                        font.pixelSize: page.px(14)
                    }
                    Figure {
                        anchors { right: fact.plain ? parent.right : sheet.left; rightMargin: fact.plain ? 0 : page.px(7); verticalCenter: parent.verticalCenter }
                        text: fact.value
                    }
                    MouseArea {
                        id: over
                        anchors.fill: parent
                        enabled: !fact.plain
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: page.copy(fact.value)
                    }
                }
            }
        }
    }

    Card {
        visible: page.online
        Eyebrow { width: parent.width; pal: page.pal; k: page.k; text: L.t("QUALITY") }
        Row {
            width: parent.width
            spacing: page.px(7)
            MiyabiIcon {
                id: mark
                text: ({ wait: "hourglass_empty", good: "check_circle", home: "home", outside: "public", down: "cloud_off" })[page.verdict.level]
                fill: 1
                color: page.verdict.level === "good" ? page.pal.seal : page.verdict.level === "wait" ? page.pal.inkMuted : page.pal.urgent
                font.pixelSize: page.px(17)
            }
            Text {
                anchors.verticalCenter: mark.verticalCenter
                width: parent.width - mark.width - parent.spacing
                text: L.t(page.verdict.text)
                color: page.pal.ink
                font.family: page.pal.text
                font.pixelSize: page.px(12)
                wrapMode: Text.WordWrap
            }
        }
        Column {
            width: parent.width
            spacing: page.px(5)
            Repeater {
                model: [
                    { label: "", key: "" },
                    { label: L.t("ROUTER"), key: "router" },
                    { label: L.t("INTERNET"), key: "internet" }
                ]
                Row {
                    id: line
                    required property var modelData
                    readonly property bool head: modelData.key.length === 0
                    readonly property var s: !head && page.online && page.info[modelData.key] || null
                    readonly property real cell: (width - page.px(78)) / 3
                    width: parent.width
                    Eyebrow { width: page.px(78); anchors.verticalCenter: parent.verticalCenter; pal: page.pal; k: page.k; text: line.modelData.label }
                    Repeater {
                        model: line.head ? [L.t("DELAY"), L.t("JITTER"), L.t("LOSS")]
                            : line.s ? [Q.ms(line.s.ms), Q.ms(line.s.jitter), Q.loss(line.s)] : ["–", "–", "–"]
                        Text {
                            required property string modelData
                            width: line.cell
                            anchors.verticalCenter: parent.verticalCenter
                            horizontalAlignment: Text.AlignRight
                            text: modelData
                            color: line.head ? page.pal.inkMuted : page.pal.ink
                            font.family: page.pal.mono
                            font.pixelSize: line.head ? page.px(8) : page.px(11)
                            font.weight: Font.Medium
                        }
                    }
                }
            }
        }
    }

    Card {
        visible: page.online && page.info.ours === true
        Item {
            width: parent.width
            height: heading.implicitHeight
            Eyebrow { id: heading; anchors.left: parent.left; pal: page.pal; k: page.k; text: "DNS" }
            Eyebrow {
                anchors.right: parent.right
                pal: page.pal; k: page.k
                text: page.busy.length > 0 && page.busy !== "reconnect" ? L.t("CHECKING…")
                    : !page.online ? "" : page.info.dns === "auto" ? L.t("FROM THE ROUTER")
                    : page.info.dns === "custom" ? L.t("YOUR OWN") : page.info.secure ? L.t("ENCRYPTED") : ""
            }
        }
        Flow {
            id: choices
            width: parent.width
            spacing: page.px(6)
            Repeater {
                model: {
                    const all = [{ id: "opendns", label: "OpenDNS" }, { id: "quad9", label: "Quad9" },
                        { id: "cloudflare", label: "Cloudflare" }, { id: "google", label: "Google" }];
                    // What the connection had before the first change made here.
                    return page.hasBefore ? all.concat([{ id: "before", label: L.t("As before") }]) : all;
                }
                Style.StyleRect {
                    id: chip
                    required property var modelData
                    readonly property bool on: page.online && page.info.dns === modelData.id
                    readonly property bool waiting: page.busy === modelData.id
                    width: modelData.id === "before" ? choices.width : Math.floor((choices.width - choices.spacing) / 2)
                    height: page.px(30)
                    radius: page.px(page.pal.radiusS + 2)
                    color: on || waiting ? page.pal.sealTint : (area.pressed ? page.pal.press : (area.containsMouse ? page.pal.hover : "transparent"))
                    border.width: 1
                    border.color: on || waiting ? page.pal.sealEdge : (area.containsMouse ? page.pal.lineStrong : page.pal.line)
                    opacity: page.busy.length > 0 && !waiting ? 0.5 : 1
                    Text {
                        anchors.centerIn: parent
                        text: chip.modelData.label
                        color: page.pal.ink
                        font.family: page.pal.text
                        font.pixelSize: page.px(12)
                        font.weight: chip.on ? Font.DemiBold : Font.Normal
                    }
                    MouseArea {
                        id: area
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: if (!chip.on) page.act(chip.modelData.id, ["dns", chip.modelData.id])
                    }
                }
            }
        }
    }
    readonly property bool hasBefore: online && !!info.before

    Text {
        visible: page.error.length > 0
        width: parent.width
        text: page.error
        color: page.pal.urgent
        font.family: page.pal.text
        font.pixelSize: page.px(12)
        wrapMode: Text.WordWrap
    }

    // Held, like the session buttons: a slip here would cut a call.
    Style.StyleRect {
        id: again
        property real held: 0
        readonly property bool working: page.busy === "reconnect"
        width: parent.width
        height: page.px(36)
        radius: page.px(page.pal.radiusM)
        color: hold.containsMouse ? page.pal.hover : page.pal.raised
        border.width: 1
        border.color: held > 0 ? page.pal.urgent : (hold.containsMouse ? page.pal.lineStrong : page.pal.line)
        opacity: page.busy.length > 0 && !working ? 0.5 : 1
        Style.StyleRect {
            anchors { left: parent.left; top: parent.top; bottom: parent.bottom; margins: 1 }
            width: (parent.width - 2) * again.held
            radius: Math.min(again.radius, width / 2)
            visible: again.held > 0
            color: page.pal.alpha(page.pal.urgent, 0.35)
        }
        NumberAnimation {
            id: fill
            target: again; property: "held"; from: 0; to: 1; duration: 800
            onFinished: { again.held = 0; page.act("reconnect", ["reconnect"]); }
        }
        Row {
            anchors.centerIn: parent
            spacing: page.px(7)
            MiyabiIcon { anchors.verticalCenter: parent.verticalCenter; text: "restart_alt"; color: page.pal.ink; font.pixelSize: page.px(16) }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: again.working ? L.t("RECONNECTING…") : again.held > 0 ? L.t("HOLD") : L.t("RECONNECT")
                color: page.pal.ink
                font.family: page.pal.mono; font.pixelSize: page.px(10); font.bold: true; font.letterSpacing: page.px(1)
            }
        }
        MouseArea {
            id: hold
            anchors.fill: parent
            hoverEnabled: true
            enabled: page.busy.length === 0
            cursorShape: Qt.PointingHandCursor
            onPressed: fill.restart()
            onReleased: { fill.stop(); again.held = 0; }
            onExited: { fill.stop(); again.held = 0; }
            onCanceled: { fill.stop(); again.held = 0; }
        }
    }
}
