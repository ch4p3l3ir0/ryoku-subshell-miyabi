import shell.barkit as Style
import QtQuick
import QtQuick.Shapes
import "../../.."
import "../../../Lang.js" as L

/*
 * Volume, microphone and brightness on Miyabi's paper: the same kanji the bar
 * uses, a brush stroke as long as the level, and the figure. Ryoku's OSD feed
 * says what to show and when; nothing here reads a device.
 */
Item {
    id: root

    property string kind: "volume"
    property var screen: null
    property real us: 1
    property bool shown: false
    property real value: 0
    property real maxValue: 1
    property bool muted: false
    property string icon: ""
    property url iconSource: ""
    property string label: ""

    readonly property string placement: "bottom"
    property real reveal: root.shown ? 1 : 0
    Behavior on reveal {
        enabled: hp.animate
        NumberAnimation { duration: root.shown ? 180 : 240; easing.type: Easing.OutCubic }
    }

    readonly property bool quiet: root.muted && root.kind !== "brightness"
    readonly property real level: root.maxValue > 0 ? Math.max(0, Math.min(1, root.value / root.maxValue)) : 0
    readonly property real halo: px(14)
    function px(v) { return Math.round(v * root.us) }

    implicitWidth: px(272) + 2 * halo
    implicitHeight: px(48) + 2 * halo

    MiyabiPalette { id: hp }

    PopupFrame {
        anchors.fill: parent
        anchors.margins: root.halo
        pal: hp
        k: root.us
        padding: 0
        opacity: root.reveal
        transform: Translate { y: (1 - root.reveal) * root.px(8) }

        Text {
            id: glyph
            anchors { left: parent.left; leftMargin: root.px(16); verticalCenter: parent.verticalCenter }
            text: root.kind === "brightness" ? "光" : root.kind === "mic" ? "声" : "音"
            color: root.quiet ? hp.urgent : hp.inkMuted
            font.family: hp.jp
            font.pixelSize: root.px(19)
        }

        Item {
            id: track
            anchors { left: glyph.right; leftMargin: root.px(14); right: figure.left; rightMargin: root.px(8); verticalCenter: parent.verticalCenter }
            height: root.px(8)
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: 1
                color: hp.line
            }
            // The brush: lands heavy, then thins out to a dry tip.
            Shape {
                id: stroke
                property real run: track.width * root.level
                Behavior on run { enabled: hp.animate; NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                readonly property real h: track.height
                readonly property real head: Math.min(run * 0.3, h * 1.6)
                visible: run > 1
                anchors.fill: parent
                opacity: root.quiet ? 0.35 : 1
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeWidth: -1
                    fillColor: hp.seal
                    startX: 0; startY: stroke.h * 0.55
                    PathQuad { x: stroke.head; y: stroke.h * 0.08; controlX: 0; controlY: stroke.h * 0.1 }
                    PathQuad { x: stroke.run; y: stroke.h * 0.36; controlX: stroke.run * 0.6; controlY: stroke.h * 0.28 }
                    PathQuad { x: stroke.run; y: stroke.h * 0.68; controlX: stroke.run + stroke.h * 0.3; controlY: stroke.h * 0.5 }
                    PathQuad { x: stroke.head; y: stroke.h * 0.94; controlX: stroke.run * 0.5; controlY: stroke.h * 0.72 }
                    PathQuad { x: 0; y: stroke.h * 0.55; controlX: 0; controlY: stroke.h }
                }
            }
            // Boosted volume: where 100 % is.
            Rectangle {
                visible: root.maxValue > 1
                x: Math.round(parent.width / root.maxValue)
                anchors.verticalCenter: parent.verticalCenter
                width: 1
                height: parent.height + root.px(4)
                color: hp.lineStrong
            }
        }

        Text {
            id: figure
            anchors { right: parent.right; rightMargin: root.px(16); verticalCenter: parent.verticalCenter }
            width: root.px(44)
            horizontalAlignment: Text.AlignRight
            text: root.quiet ? L.t("MUTE") : Math.round(root.value * 100) + "%"
            color: root.quiet ? hp.urgent : hp.ink
            font.family: hp.text
            font.pixelSize: root.px(root.quiet ? 12 : 14)
            font.weight: Font.Medium
            font.features: { "tnum": 1 }
        }
    }
}
