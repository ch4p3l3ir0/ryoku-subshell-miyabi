import shell.barkit as Style
import QtQuick
import shell.services as Shell
import "Lang.js" as L

// The computer at a glance: plain figures, no graphs. Ryoku's monitors only
// sample while something on screen owns them, hence `live`.
Style.StyleRect {
    id: root

    required property var pal
    property real k: 1
    property bool live: true

    function px(v) { return Math.round(v * root.k) }
    function own(on) {
        Shell.Sysinfo.setActive(root, on);
        Shell.StatsFeed.setActive(root, on);
    }
    onLiveChanged: own(live)
    Component.onCompleted: own(live)
    Component.onDestruction: own(false)

    readonly property var figures: {
        const S = Shell.Sysinfo, F = Shell.StatsFeed;
        const out = [{ label: "CPU", value: Math.round(S.cpu * 100) + "%", hot: S.cpu >= 0.9 }];
        if (F.gpuAvailable) out.push({ label: "GPU", value: Math.round(F.gpuPct) + "%", hot: false });
        out.push({ label: "RAM", value: Math.round(S.mem * 100) + "%", hot: S.mem >= 0.9 });
        if (S.hasTemp) out.push({ label: "TEMP", value: Math.round(S.tempC) + "°", hot: S.tempC >= 85 });
        if (F.diskTotalGiB > 0) {
            const used = F.diskUsedGiB / F.diskTotalGiB;
            out.push({ label: L.t("DISK"), value: Math.round(used * 100) + "%", hot: used >= 0.9 });
        }
        return out;
    }

    width: parent ? parent.width : px(300)
    implicitHeight: px(52)
    height: implicitHeight
    radius: px(pal.radiusM)
    color: pal.raised
    border.width: 1
    border.color: pal.lineSoft

    Row {
        id: cells
        anchors { left: parent.left; right: parent.right; margins: root.px(6); verticalCenter: parent.verticalCenter }
        Repeater {
            // a count, so a new sample updates the text instead of rebuilding it
            model: root.figures.length
            Column {
                id: cell
                required property int index
                readonly property var f: root.figures[index] || ({ label: "", value: "", hot: false })
                width: cells.width / Math.max(1, root.figures.length)
                spacing: root.px(2)
                Text {
                    width: parent.width; horizontalAlignment: Text.AlignHCenter
                    text: cell.f.value
                    color: cell.f.hot ? root.pal.urgent : root.pal.ink
                    font.family: root.pal.text; font.pixelSize: root.px(15); font.weight: Font.Medium
                    font.features: { "tnum": 1 }
                }
                Eyebrow { width: parent.width; horizontalAlignment: Text.AlignHCenter; pal: root.pal; k: root.k; text: cell.f.label }
            }
        }
    }
}
