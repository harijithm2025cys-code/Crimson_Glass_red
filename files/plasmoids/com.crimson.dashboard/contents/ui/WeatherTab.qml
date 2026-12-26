import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: t
    required property var d
    readonly property var w: d.w
    spacing: 10
    component Stat: Row {
        property string icon; property string label; property string value
        spacing: 8
        Ico { width: 32; height: 32; source: parent.icon; color: "#dc143c"; anchors.verticalCenter: parent.verticalCenter }
        Column { Txt { text: label; color: "#b39aa0"; font.pixelSize: 12 } Txt { text: value; font.weight: Font.DemiBold } }
    }
    RowLayout {
        Layout.leftMargin: 14; Layout.rightMargin: 14
        Column {
            Txt { text: t.d.city; font.pixelSize: 28; font.weight: Font.DemiBold }
            Txt { text: Qt.formatDate(new Date(), "dddd, MMMM d"); color: "#b39aa0"; font.pixelSize: 12 }
        }
        Item { Layout.fillWidth: true }
        Row {
            spacing: 20
            Stat { icon: "weather-clear-symbolic"; label: "Sunrise"; value: t.w ? t.w.daily.sunrise[0].slice(11) : "--" }
            Stat { icon: "weather-clear-night-symbolic"; label: "Sunset"; value: t.w ? t.w.daily.sunset[0].slice(11) : "--" }
        }
    }
    Box {
        Layout.fillWidth: true; implicitHeight: 128; radius: 60
        Row {
            anchors.centerIn: parent; spacing: 20
            Ico { width: 100; height: 100; source: t.w ? t.d.icon(t.w.current.weather_code) : "weather-none-available-symbolic" }
            Column {
                anchors.verticalCenter: parent.verticalCenter; spacing: -4
                Txt { text: t.w ? Math.round(t.w.current.temperature_2m) + "°C" : "--"; font.pixelSize: 56; font.weight: Font.Medium; color: "#ff4060" }
                Txt { leftPadding: 5; text: t.w ? t.d.sky(t.w.current.weather_code) : t.d.status; color: "#b39aa0"; font.pixelSize: 14 }
            }
        }
    }
    RowLayout {
        spacing: 10
        Repeater {
            model: [["raindrop", "Humidity", t.w ? t.w.current.relative_humidity_2m + "%" : "--", "#e3a6b1"],
                    ["temperature-normal-symbolic", "Feels like", t.w ? Math.round(t.w.current.apparent_temperature) + "°C" : "--", "#ff4060"],
                    ["weather-overcast-symbolic", "Wind", t.w ? Math.round(t.w.current.wind_speed_10m) + " km/h" : "--", "#dc143c"]]
            Box {
                required property var modelData
                Layout.fillWidth: true; Layout.preferredWidth: 1; implicitHeight: 60; radius: 14
                Row { anchors.centerIn: parent; spacing: 10
                    Ico { width: 26; height: 26; source: modelData[0]; color: modelData[3]; anchors.verticalCenter: parent.verticalCenter }
                    Column { Txt { text: modelData[1]; font.pixelSize: 12; opacity: 0.7 } Txt { text: modelData[2]; font.weight: Font.DemiBold } } }
            }
        }
    }
    Txt { Layout.topMargin: 6; Layout.leftMargin: 10; text: "7-day forecast"; font.pixelSize: 14; font.weight: Font.DemiBold }
    RowLayout {
        spacing: 10; Layout.minimumHeight: 130
        Repeater {
            model: t.w ? t.w.daily.time.length : 0
            Box {
                required property int index
                readonly property date day: new Date(t.w.daily.time[index] + "T12:00")
                Layout.fillWidth: true; Layout.preferredWidth: 1; implicitHeight: 130; radius: 18
                Column { anchors.centerIn: parent; spacing: 5
                    Txt { anchors.horizontalCenter: parent.horizontalCenter; text: index === 0 ? "Today" : Qt.formatDate(day, "ddd"); color: "#ff4060"; font.weight: Font.DemiBold; font.pixelSize: 14 }
                    Txt { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDate(day, "MMM d"); color: "#b39aa0"; font.pixelSize: 12 }
                    Ico { anchors.horizontalCenter: parent.horizontalCenter; width: 36; height: 36; source: t.d.icon(t.w.daily.weather_code[index]) }
                    Txt { anchors.horizontalCenter: parent.horizontalCenter; text: Math.round(t.w.daily.temperature_2m_min[index]) + "° / " + Math.round(t.w.daily.temperature_2m_max[index]) + "°"; color: "#dc143c"; font.weight: Font.DemiBold; font.pixelSize: 12 } }
            }
        }
    }
    Item { Layout.fillHeight: true }
}
