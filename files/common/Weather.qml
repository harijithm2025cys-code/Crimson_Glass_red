import QtQuick
import QtQuick.Layouts
import "Location.js" as Loc
Card {
    id: w
    title: "Weather · " + Loc.name
    property var data_: null
    property string status: "Loading…"
    property bool forecast: false
    function sky(c) { return c === 0 ? "☀ Clear" : c <= 3 ? "⛅ Cloudy" : c <= 48 ? "🌫 Fog" : c <= 67 ? "🌧 Rain" : c <= 77 ? "❄ Snow" : c <= 82 ? "🌧 Showers" : c <= 86 ? "❄ Snow showers" : "⛈ Storm" }
    function load() {
        const x = new XMLHttpRequest()
        x.onreadystatechange = () => {
            if (x.readyState !== 4) return
            try { if (x.status !== 200) throw 0; data_ = JSON.parse(x.responseText); status = "" }
            catch (e) { status = "Weather unavailable" }
        }
        x.open("GET", "https://api.open-meteo.com/v1/forecast?latitude=" + Loc.latitude + "&longitude=" + Loc.longitude
            + "&current=temperature_2m,apparent_temperature,relative_humidity_2m,wind_speed_10m,weather_code&daily=weather_code,temperature_2m_max,temperature_2m_min&timezone=auto")
        x.send()
    }
    Timer { interval: 900000; running: true; repeat: true; triggeredOnStart: true; onTriggered: w.load() }
    Label { visible: w.status !== ""; text: w.status }
    Label { visible: !!w.data_; font.pixelSize: 30; text: w.data_ ? Math.round(w.data_.current.temperature_2m) + "°C" : "" }
    Label { visible: !!w.data_; text: w.data_ ? w.sky(w.data_.current.weather_code) : "" }
    Label { visible: !!w.data_; text: w.data_ ? "Feels " + Math.round(w.data_.current.apparent_temperature) + "°  Humidity " + w.data_.current.relative_humidity_2m + "%  Wind " + Math.round(w.data_.current.wind_speed_10m) + " km/h" : "" }
    Repeater {
        model: w.forecast && w.data_ ? w.data_.daily.time.length : 0
        Label {
            required property int index
            text: Qt.formatDate(new Date(w.data_.daily.time[index] + "T12:00"), "ddd") + "   " + w.sky(w.data_.daily.weather_code[index]) + "   "
                + Math.round(w.data_.daily.temperature_2m_max[index]) + "° / " + Math.round(w.data_.daily.temperature_2m_min[index]) + "°"
        }
    }
}
