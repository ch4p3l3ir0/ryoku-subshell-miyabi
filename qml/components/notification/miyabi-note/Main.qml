pragma ComponentBehavior: Bound

import shell.barkit as Style
import QtQuick
import shell.services as Shell
import "../../.."
import "../../../MiyabiData.js" as HD
import "../../../Lang.js" as L

/*
 * One notification on Miyabi's paper. Ryoku keeps the server, the column and
 * the timing; this draws the note. A click does what the app offers, a right
 * click or × puts it away.
 */
Item {
    id: root

    property var notification: null
    property real us: 1
    property int lifespanMs: 0
    property string position: "Right"
    property bool showImages: false

    // The note outlives its entry while it leaves, so nothing reads it bare.
    readonly property var n: notification || ({})
    readonly property string app: String(n?.appName || "") || L.t("System")
    readonly property bool urgent: n?.urgency === 2
    readonly property var all: n?.actions || []
    readonly property var own: all.find(a => a && a.identifier === "default") || null
    readonly property var offers: all.filter(a => a && a.identifier !== "default" && String(a.text || "").length > 0).slice(0, 3)
    readonly property string iconName: String(n?.appIcon || "")
    // notify-send hands a named icon over as the image
    readonly property string symbol: ((iconName + "\n" + String(n?.image || "")).match(/material:([a-z0-9_]+)/) || ["", ""])[1]
    readonly property string picture: showImages && n?.image && symbol === "" ? Shell.Notifs.imageUrl(n?.image, false) : ""
    // Tags go, entities stay for StyledText to read.
    readonly property string body: String(n?.body || "").replace(/<br\s*\/?>/gi, " ").replace(/<[^>]*>/g, "").replace(/\s+/g, " ").trim()

    function px(v) { return Math.round(v * root.us) }
    function leave() { if (root.notification) Shell.Notifs.dismiss(root.notification) }
    function open() {
        if (!root.notification) return;
        if (root.own) root.own.invoke();
        root.leave();
    }

    readonly property int halo: px(8)
    implicitWidth: px(340) + 2 * halo
    // Added up here, not read off the Column: that settles a frame later, and the
    // stack would already have placed the next note over this one.
    readonly property int textW: (width > 0 ? width - 2 * halo : px(340)) - px(12 + 34 + 12 + 14)
    readonly property real textH: px(16) + px(3) + title.implicitHeight
        + (body.length > 0 ? px(3) + words.implicitHeight : 0)
        + (pictureShown ? px(4) + px(120) + 2 * px(3) : 0)
        + (offers.length > 0 ? px(3) + px(26) + 2 * px(3) : 0)
    readonly property bool pictureShown: picture !== "" && shot.status !== Image.Error
    implicitHeight: Math.max(px(58), Math.ceil(textH) + px(24)) + 2 * halo

    MiyabiPalette { id: hp }

    property real landed: 0
    Component.onCompleted: landed = 1
    Behavior on landed { enabled: hp.animate; NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

    PopupFrame {
        id: note
        anchors.fill: parent
        anchors.margins: root.halo
        pal: hp
        k: root.us
        padding: 0
        opacity: root.landed
        transform: Translate { x: (1 - root.landed) * root.px(root.position.indexOf("Left") >= 0 ? -18 : 18) }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: Qt.PointingHandCursor
            onClicked: mouse => mouse.button === Qt.RightButton ? root.leave() : root.open()
        }

        // The app's stamp; pressed in the seal's colour only when it is urgent.
        Style.StyleRect {
            id: stamp
            x: root.px(12); y: root.px(12)
            width: root.px(34); height: width
            radius: root.px(hp.radiusS + 2)
            color: root.urgent ? hp.seal : hp.raised
            border.width: root.urgent ? 0 : 1
            border.color: hp.lineSoft
            Image {
                id: appImage
                anchors.centerIn: parent
                width: root.px(20); height: width
                sourceSize: Qt.size(width * 2, height * 2)
                source: root.urgent || root.symbol ? "" : root.iconName ? Shell.Notifs.imageUrl(root.iconName, true)
                    : Shell.Icons.appIcon(String(root.n?.desktopEntry || root.n?.appName || ""))
                visible: status === Image.Ready
                asynchronous: true
                mipmap: true
            }
            MiyabiIcon {
                anchors.centerIn: parent
                visible: !root.urgent && root.symbol !== ""
                text: root.symbol
                color: hp.ink
                font.pixelSize: root.px(20)
            }
            Text {
                anchors.centerIn: parent
                visible: root.urgent || (!appImage.visible && root.symbol === "")
                text: root.urgent ? "急" : HD.stampGlyph(root.app)
                color: root.urgent ? hp.onSeal : hp.ink
                font.family: hp.jp
                font.pixelSize: root.px(18)
            }
        }

        Column {
            id: body_
            x: root.px(12 + 34 + 12); y: root.px(11)
            width: root.textW
            spacing: root.px(3)

            Item {
                width: parent.width
                height: root.px(16)
                Eyebrow {
                    anchors { left: parent.left; right: time.left; rightMargin: root.px(8); verticalCenter: parent.verticalCenter }
                    pal: hp; k: root.us
                    color: root.urgent ? hp.urgent : hp.inkMuted
                    text: root.app.toUpperCase()
                }
                Eyebrow {
                    id: time
                    anchors { right: close.left; rightMargin: root.px(6); verticalCenter: parent.verticalCenter }
                    pal: hp; k: root.us
                    text: root.notification ? Shell.Notifs.shortTimeLabel(root.notification, Date.now()) : ""
                }
                MiyabiIcon {
                    id: close
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                    text: "close"
                    color: closeArea.containsMouse ? hp.ink : hp.inkMuted
                    font.pixelSize: root.px(14)
                    MouseArea { id: closeArea; anchors.fill: parent; anchors.margins: -root.px(6); hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.leave() }
                }
            }
            Text {
                id: title
                width: root.textW
                text: String(root.n?.summary || "")
                textFormat: Text.PlainText
                color: hp.ink
                font.family: hp.text
                font.pixelSize: root.px(14)
                font.weight: Font.Medium
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }
            Text {
                id: words
                width: root.textW
                visible: root.body.length > 0
                text: root.body
                textFormat: Text.StyledText
                color: hp.inkMuted
                font.family: hp.text
                font.pixelSize: root.px(12)
                wrapMode: Text.Wrap
                maximumLineCount: 3
                elide: Text.ElideRight
            }
            Item { width: 1; height: root.px(4); visible: root.pictureShown }
            Style.StyleRect {
                width: parent.width
                height: root.px(120)
                visible: root.pictureShown
                radius: root.px(hp.radiusS)
                color: hp.raised
                clip: true
                Image { id: shot; anchors.fill: parent; source: root.picture; fillMode: Image.PreserveAspectCrop; asynchronous: true }
            }
            Item { width: 1; height: root.px(3); visible: root.offers.length > 0 }
            Row {
                visible: root.offers.length > 0
                width: parent.width
                spacing: root.px(6)
                Repeater {
                    model: root.offers
                    Style.StyleRect {
                        id: offer
                        required property var modelData
                        width: Math.min(word.implicitWidth + root.px(22), (body_.width - root.px(6) * (root.offers.length - 1)) / root.offers.length)
                        height: root.px(26)
                        radius: root.px(hp.radiusS)
                        color: offerArea.pressed ? hp.press : (offerArea.containsMouse ? hp.hover : hp.raised)
                        border.width: 1
                        border.color: hp.lineSoft
                        Text {
                            id: word
                            anchors { fill: parent; leftMargin: root.px(10); rightMargin: root.px(10) }
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            text: String(offer.modelData.text)
                            textFormat: Text.PlainText
                            elide: Text.ElideRight
                            color: hp.ink
                            font.family: hp.text
                            font.pixelSize: root.px(11)
                            font.weight: Font.Medium
                        }
                        MouseArea { id: offerArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { offer.modelData.invoke(); root.leave(); } }
                    }
                }
            }
        }

        // The time it stays, as ink that runs out.
        Rectangle {
            id: left
            property real rest: 1
            visible: root.lifespanMs > 0
            anchors { left: parent.left; bottom: parent.bottom; leftMargin: root.px(12); bottomMargin: 1 }
            width: (parent.width - root.px(24)) * rest
            height: Math.max(1, root.px(1.5))
            color: root.urgent ? hp.urgent : hp.alpha(hp.sealHex, 0.6)
            NumberAnimation on rest { running: root.lifespanMs > 0; from: 1; to: 0; duration: Math.max(1, root.lifespanMs) }
        }
    }
}
