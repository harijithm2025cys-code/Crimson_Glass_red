import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root
    property int tab: 0
    readonly property var pages: [["Dashboard", "dashboard-show-symbolic"], ["Media", "view-media-playlist-symbolic"], ["Performance", "speedometer-symbolic"], ["Weather", "weather-few-clouds-symbolic"]]
    readonly property var sizes: [[900, 522], [960, 412], [964, 484], [860, 572]]
    preferredRepresentation: compactRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    Plasmoid.icon: "view-dashboard"
    toolTipMainText: "Crimson Dashboard"

    component TabStrip: RowLayout {
        id: strip
        spacing: 0
        Repeater {
            model: root.pages
            Item {
                id: entry
                required property var modelData
                required property int index
                readonly property bool current: root.tab === index
                Layout.fillWidth: true; Layout.fillHeight: true; Layout.preferredWidth: 1
                implicitWidth: 112; implicitHeight: 62
                Rectangle { anchors.fill: parent; anchors.margins: 3; anchors.bottomMargin: 8; radius: 14; color: "#2edc143c"; visible: entry.current }
                Column {
                    anchors.verticalCenterOffset: -3
                    anchors.centerIn: parent; spacing: 1
                    Ico { anchors.horizontalCenter: parent.horizontalCenter; source: entry.modelData[1]; color: entry.current ? "#ff4060" : "#c9b4b9" }
                    Txt { anchors.horizontalCenter: parent.horizontalCenter; text: entry.modelData[0]; color: entry.current ? "#ff4060" : "#c9b4b9" }
                }
                Rectangle { anchors.bottom: parent.bottom; anchors.horizontalCenter: parent.horizontalCenter; width: 70; height: 3; radius: 2; color: "#ff4060"; visible: entry.current }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.tab = entry.index
                    onWheel: e => root.tab = Math.max(0, Math.min(3, root.tab + (e.angleDelta.y < 0 ? 1 : -1)))
                }
            }
        }
    }
    compactRepresentation: Item {
        Layout.minimumWidth: 460; Layout.preferredWidth: 460
        Rectangle { anchors.centerIn: parent; width: 140; height: 5; radius: 3; color: "#ff4060" }
        MouseArea {
            anchors.fill: parent; hoverEnabled: true
            onEntered: open.restart()
            onExited: open.stop()
            onClicked: root.expanded = !root.expanded
            Timer { id: open; interval: 180; onTriggered: root.expanded = true }
        }
    }
    fullRepresentation: Item {
        readonly property var size: root.sizes[root.tab]
        Layout.preferredWidth: size[0]; Layout.preferredHeight: size[1]
        Layout.minimumWidth: size[0]; Layout.minimumHeight: size[1]
        Layout.maximumWidth: size[0]; Layout.maximumHeight: size[1]
        Data { id: hub }
        Rectangle { anchors.fill: parent; radius: 26; color: "#a60a0709" }
        ColumnLayout {
            anchors.fill: parent; anchors.margins: 12; spacing: 0
            TabStrip { Layout.fillWidth: true; Layout.maximumHeight: 62 }
            Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: "#3a1a22"; Layout.bottomMargin: 10 }
            Loader {
                Layout.fillWidth: true; Layout.fillHeight: true
                sourceComponent: [dash, media, perf, weather][root.tab]
            }
        }
        Component { id: dash; DashTab { d: hub } }
        Component { id: media; MediaTab { d: hub } }
        Component { id: perf; PerfTab { d: hub } }
        Component { id: weather; WeatherTab { d: hub } }
    }
}
