import QtQuick
import Quickshell
import Quickshell.Io
import "InkMath.js" as InkMath

// The palette of a bar without paper. Ryoku already measures how light each
// part of the wallpaper is; the cells under the bar's edge decide the ink.
Item {
    id: root

    property string edge: "top"
    property var tone: null
    readonly property var levels: {
        const t = root.tone;
        if (!t || !Array.isArray(t.grid) || !(t.cols > 0) || !(t.rows > 0) || t.grid.length < t.cols * t.rows) return [];
        const out = [], side = root.edge === "left" || root.edge === "right";
        for (let i = 0; i < (side ? t.rows : t.cols); ++i)
            out.push(Number(side ? t.grid[i * t.cols + (root.edge === "left" ? 0 : t.cols - 1)]
                : t.grid[(root.edge === "bottom" ? t.rows - 1 : 0) * t.cols + i]) || 0);
        return out;
    }
    // Without a measure the bar keeps its paper.
    readonly property var bare: levels.length ? InkMath.onWallpaper(levels) : null
    readonly property alias pal: palette
    MiyabiPalette { id: palette; bare: root.bare }

    FileView {
        id: file
        path: Quickshell.env("HOME") + "/.cache/ryoku/wallpaper-tone.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: { try { root.tone = JSON.parse(file.text()); } catch (e) {} }
        onLoadFailed: root.tone = null
    }
}
