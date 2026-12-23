import shell.barkit as Style
import QtQuick
import Ryoku.Ui.Singletons
import shell.services as Shell
import "Lang.js" as L

// How much of the Claude plan is used: the 5 hour and the weekly limit, with
// the time each one starts over. Ryoku's collector asks for the figures, with
// Claude Code's own login, only while this is on screen (`live`).
Style.StyleRect {
    id: root

    required property var pal
    property real k: 1
    property bool live: true
    property bool counted: false

    readonly property var use: Shell.AiUsage.tool("claude")
    readonly property bool available: use.has && (use.has5h || use.has7d)
    readonly property int warnAt: 80
    property real now: Date.now() / 1000
    Timer { interval: 30000; repeat: true; triggeredOnStart: true; running: root.live; onTriggered: root.now = Date.now() / 1000 }

    function count(on) {
        if (on === root.counted) return;
        root.counted = on;
        Shell.AiUsage.consumers += on ? 1 : -1;
    }
    onLiveChanged: count(live)
    Component.onCompleted: count(live)
    Component.onDestruction: count(false)

    function px(v) { return Math.round(v * root.k) }
    // A time today, or the weekday when it is later than that.
    function when(ts) {
        const d = new Date(ts * 1000);
        return d.toDateString() === new Date(root.now * 1000).toDateString()
            ? TimeFormat.format(d) : d.toLocaleDateString(Qt.locale(L.LANGUAGE === "en" ? "en_US" : ""), "ddd");
    }
    // Once its time is past, a limit has started over.
    function limit(label, pct, reset) {
        const over = reset > 0 && reset <= root.now;
        return { label: label, pct: over ? 0 : pct, reset: reset > 0 && !over ? root.when(reset) : "" };
    }
    readonly property var limits: [
        use.has5h ? limit(L.t("5 HOURS"), use.pct5h, use.reset5h) : null,
        use.has7d ? limit(L.t("WEEK"), use.pct7d, use.reset7d) : null
    ].filter(Boolean)

    readonly property var note: {
        if (limits.some(l => l.pct >= 100)) return { text: L.t("Limit reached"), hot: true };
        if (!use.fresh) return { text: L.t("Last known"), hot: false };
        for (const weekly of [false, true]) {
            const pace = Shell.AiUsage.pace("claude", weekly, root.now);
            if (pace.available && pace.exhaustTs > 0 && pace.delta > 10)
                return { text: L.t("Runs out") + " " + root.when(pace.exhaustTs), hot: true };
        }
        return { text: L.t("On pace"), hot: false };
    }

    width: parent ? parent.width : px(300)
    implicitHeight: body.implicitHeight + 2 * px(10)
    height: implicitHeight
    radius: px(pal.radiusM)
    color: pal.raised
    border.width: 1
    border.color: pal.lineSoft

    Column {
        id: body
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: root.px(10) }
        spacing: root.px(7)

        Item {
            width: parent.width
            height: noteText.implicitHeight
            Eyebrow {
                anchors { left: parent.left; baseline: noteText.baseline }
                pal: root.pal; k: root.k
                text: "CLAUDE"
            }
            Text {
                id: noteText
                anchors.right: parent.right
                text: root.note.text
                color: root.note.hot ? root.pal.urgent : root.pal.inkMuted
                font.family: root.pal.text
                font.pixelSize: root.px(11)
            }
        }

        Repeater {
            // a count, so new figures move the bars instead of rebuilding them
            model: root.limits.length
            Item {
                id: row
                required property int index
                readonly property var l: root.limits[index] || ({ label: "", pct: 0, reset: "" })
                readonly property bool hot: l.pct >= root.warnAt
                width: body.width
                height: root.px(18)

                Eyebrow {
                    id: name
                    anchors.verticalCenter: parent.verticalCenter
                    width: root.px(54)
                    pal: root.pal; k: root.k
                    text: row.l.label
                }
                Rectangle {
                    anchors { left: name.right; right: figure.left; rightMargin: root.px(6); verticalCenter: parent.verticalCenter }
                    height: Math.max(3, root.px(5))
                    radius: height / 2
                    color: root.pal.hover
                    Rectangle {
                        visible: row.l.pct > 0
                        width: Math.max(height, parent.width * Math.min(100, row.l.pct) / 100)
                        height: parent.height
                        radius: height / 2
                        color: row.hot ? root.pal.urgent : root.pal.seal
                        Behavior on width { enabled: root.pal.animate; NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
                    }
                }
                Text {
                    id: figure
                    anchors { right: reset.left; verticalCenter: parent.verticalCenter }
                    width: root.px(38)
                    horizontalAlignment: Text.AlignRight
                    text: row.l.pct + "%"
                    color: row.hot ? root.pal.urgent : root.pal.ink
                    font.family: root.pal.text
                    font.pixelSize: root.px(13)
                    font.weight: Font.Medium
                    font.features: { "tnum": 1 }
                }
                Row {
                    id: reset
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                    width: root.px(76)
                    leftPadding: root.px(10)
                    spacing: root.px(3)
                    visible: row.l.reset !== ""
                    MiyabiIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "refresh"
                        color: root.pal.inkMuted
                        font.pixelSize: root.px(12)
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.l.reset
                        color: root.pal.inkMuted
                        font.family: root.pal.text
                        font.pixelSize: root.px(11)
                        font.features: { "tnum": 1 }
                    }
                }
            }
        }
    }
}
