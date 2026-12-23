pragma ComponentBehavior: Bound

import shell.barkit as Style
import QtQuick
import shell.services as Shell
import "WeatherIcons.js" as Sky
import "Lang.js" as L

// The Weather sheet 天: now, the next hours and the next days, from Ryoku's own
// weather service (place and unit are set in Ryoku Settings).
Column {
    id: page

    required property var pal
    property real k: 1
    readonly property var now: Shell.Weather.current

    function px(v) { return Math.round(v * page.k) }

    spacing: px(12)

    Text {
        visible: !Shell.Weather.available
        width: parent.width
        text: Shell.Weather.errorText || L.t("Fetching the weather…")
        color: page.pal.inkMuted
        font.family: page.pal.text
        font.pixelSize: page.px(12)
        wrapMode: Text.WordWrap
    }

    Item {
        visible: Shell.Weather.available
        width: parent.width
        height: big.implicitHeight
        Text {
            id: big
            text: Sky.deg(Shell.Weather.tempNow)
            color: page.pal.ink
            font.family: page.pal.display
            font.pixelSize: page.px(42)
        }
        Column {
            anchors { left: big.right; leftMargin: page.px(14); right: parent.right; verticalCenter: parent.verticalCenter }
            spacing: page.px(3)
            Text {
                width: parent.width
                text: L.t(Shell.Weather.conditionText)
                color: page.pal.ink
                font.family: page.pal.text
                font.pixelSize: page.px(14)
                font.weight: Font.Medium
                elide: Text.ElideRight
            }
            Eyebrow {
                width: parent.width; pal: page.pal; k: page.k
                text: L.t("FEELS") + " " + Sky.deg(Shell.Weather.feels) + " · " + L.t("HUMIDITY") + " " + Shell.Weather.humidity + "%"
            }
        }
    }

    Row {
        visible: Shell.Weather.available && Shell.Weather.hourly.length > 0
        spacing: page.px(7)
        readonly property var rain: Sky.rain(Shell.Weather.hourly)
        Style.MaterialIcon {
            anchors.verticalCenter: parent.verticalCenter
            text: "umbrella"
            fill: parent.rain ? 1 : 0
            color: parent.rain ? page.pal.seal : page.pal.inkMuted
            font.pixelSize: page.px(17)
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: !parent.rain ? L.t("No rain in the next 12 hours")
                : parent.rain.hours === 0 ? L.t("Raining now") : L.t("Rain around") + " " + parent.rain.time
            color: parent.rain ? page.pal.ink : page.pal.inkMuted
            font.family: page.pal.text
            font.pixelSize: page.px(12)
        }
    }

    Style.StyleRect {
        visible: Shell.Weather.available && Shell.Weather.hourly.length > 0
        width: parent.width
        height: hours.implicitHeight + page.px(20)
        radius: page.px(page.pal.radiusM)
        color: page.pal.raised
        border.width: 1
        border.color: page.pal.lineSoft
        Row {
            id: hours
            anchors { left: parent.left; right: parent.right; margins: page.px(8); verticalCenter: parent.verticalCenter }
            Repeater {
                model: Shell.Weather.hourly.slice(0, 6)
                Column {
                    id: hour
                    required property var modelData
                    width: hours.width / 6
                    spacing: page.px(4)
                    Eyebrow { width: parent.width; horizontalAlignment: Text.AlignHCenter; pal: page.pal; k: page.k; font.letterSpacing: 0; text: String(hour.modelData.time || "").toUpperCase() }
                    Style.MaterialIcon {
                        width: parent.width; horizontalAlignment: Text.AlignHCenter
                        text: Sky.symbol(hour.modelData.code, hour.modelData.isDay)
                        color: page.pal.ink; fill: 1; font.pixelSize: page.px(20)
                    }
                    Text {
                        width: parent.width; horizontalAlignment: Text.AlignHCenter
                        text: Sky.deg(hour.modelData.temp)
                        color: page.pal.ink; font.family: page.pal.text; font.pixelSize: page.px(12); font.weight: Font.Medium
                    }
                }
            }
        }
    }

    Style.StyleRect {
        visible: Shell.Weather.available && Shell.Weather.daily.length > 0
        width: parent.width
        height: days.implicitHeight + page.px(16)
        radius: page.px(page.pal.radiusM)
        color: page.pal.raised
        border.width: 1
        border.color: page.pal.lineSoft
        Column {
            id: days
            anchors { left: parent.left; right: parent.right; leftMargin: page.px(14); rightMargin: page.px(14); verticalCenter: parent.verticalCenter }
            Repeater {
                model: Shell.Weather.daily.slice(0, 5).map((d, i) => Object.assign({}, d, { day: i === 0 ? L.t("Today") : L.t(d.day) }))
                Item {
                    id: day
                    required property var modelData
                    width: days.width
                    height: page.px(26)
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width * 0.45
                        text: String(day.modelData.day || "")
                        color: page.pal.ink; font.family: page.pal.text; font.pixelSize: page.px(12); elide: Text.ElideRight
                    }
                    Style.MaterialIcon {
                        anchors.centerIn: parent
                        text: Sky.symbol(day.modelData.code, true)
                        color: page.pal.ink; fill: 1; font.pixelSize: page.px(18)
                    }
                    Row {
                        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                        spacing: page.px(10)
                        Text { text: Sky.deg(day.modelData.low); color: page.pal.inkMuted; font.family: page.pal.text; font.pixelSize: page.px(12) }
                        Text { text: Sky.deg(day.modelData.high); color: page.pal.ink; font.family: page.pal.text; font.pixelSize: page.px(12); font.weight: Font.Medium }
                    }
                }
            }
        }
    }
}
