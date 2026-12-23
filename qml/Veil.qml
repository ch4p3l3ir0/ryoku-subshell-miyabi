import QtQuick

// What is left of the paper on a bar without it: a breath of shade, only over
// the cells of the wallpaper where the ink could not be read, none elsewhere.
Rectangle {
    id: root

    required property var bare
    property bool vertical: false
    // the stretch of the bar this covers, 0..1
    property real from: 0
    property real to: 1

    function at(t) {
        const v = root.bare ? root.bare.veil : [];
        if (!v.length) return 0;
        const p = Math.max(0, Math.min(v.length - 1, (root.from + (root.to - root.from) * t) * v.length - 0.5));
        const a = Math.floor(p), b = Math.min(v.length - 1, a + 1);
        return v[a] + (v[b] - v[a]) * (p - a);
    }
    function shade(t) {
        const c = Qt.color(root.bare ? root.bare.paper : "black");
        return Qt.rgba(c.r, c.g, c.b, root.at(t));
    }
    antialiasing: true
    gradient: Gradient {
        orientation: root.vertical ? Gradient.Vertical : Gradient.Horizontal
        GradientStop { position: 0; color: root.shade(0) }
        GradientStop { position: 0.0625; color: root.shade(0.0625) }
        GradientStop { position: 0.1875; color: root.shade(0.1875) }
        GradientStop { position: 0.3125; color: root.shade(0.3125) }
        GradientStop { position: 0.4375; color: root.shade(0.4375) }
        GradientStop { position: 0.5625; color: root.shade(0.5625) }
        GradientStop { position: 0.6875; color: root.shade(0.6875) }
        GradientStop { position: 0.8125; color: root.shade(0.8125) }
        GradientStop { position: 0.9375; color: root.shade(0.9375) }
        GradientStop { position: 1; color: root.shade(1) }
    }
}
