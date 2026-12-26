// Caelestia-style workspaces with a sliding indicator, followed by the active window.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as P5
import org.kde.taskmanager as TaskManager

PlasmoidItem {
    id: root
    preferredRepresentation: compactRepresentation
    toolTipMainText: ""
    toolTipSubText: ""
    hideOnWindowDeactivate: true
    property int winRow: -1
    property string winTitle: ""
    property bool overTitle: false
    property bool overPopup: false
    function hoverChanged() { if (overTitle || overPopup) closer.stop(); else { opener.stop(); if (expanded) closer.restart() } }
    onOverTitleChanged: { hoverChanged(); if (overTitle && !expanded && winRow >= 0) opener.restart() }
    onOverPopupChanged: hoverChanged()
    Timer { id: opener; interval: 250; onTriggered: root.expanded = true }
    Timer { id: closer; interval: 500; onTriggered: root.expanded = false }
    function act(what) {
        if (winRow < 0 || winRow >= tasks.count) return
        const i = tasks.makeModelIndex(winRow)
        if (what === 0) tasks.requestToggleMinimized(i)
        else if (what === 1) tasks.requestToggleMaximized(i)
        else tasks.requestClose(i)
        expanded = false
    }
    Plasmoid.backgroundHints: "NoBackground"
    TaskManager.VirtualDesktopInfo { id: vd }
    TaskManager.TasksModel { id: tasks; filterByVirtualDesktop: false; groupMode: TaskManager.TasksModel.GroupDisabled }
    property var occupied: ({})
    property string title: ""
    property var icon: "user-desktop"
    readonly property int current: Math.max(0, vd.desktopIds.indexOf(vd.currentDesktop))
    function scan() {
        const o = {}
        let t = "", i = "user-desktop"
        for (let k = 0; k < watch.count; k++) {
            const w = watch.objectAt(k)
            if (!w) continue
            for (const d of w.desktops) o[d] = true
            if (w.active) { t = w.name; i = w.deco; if (!root.expanded) { root.winRow = k; root.winTitle = w.full } }
        }
        occupied = o; title = t; icon = i
    }
    P5.DataSource { id: sh; engine: "executable"; onNewData: source => disconnectSource(source) }
    function go(index) { sh.connectSource("gdbus call --session --dest org.kde.KWin --object-path /KWin --method org.kde.KWin.setCurrentDesktop " + (index + 1)) }
    function step(n) {
        const next = current + n
        if (next >= 0 && next < vd.desktopIds.length) go(next)
    }
    Instantiator {
        id: watch
        model: tasks
        delegate: QtObject {
            required property var model
            readonly property bool active: model.IsActive === true
            readonly property string name: model.AppName || model.display || ""
            readonly property var deco: model.decoration
            readonly property string full: model.display || ""
            readonly property var desktops: model.VirtualDesktops || []
            onActiveChanged: Qt.callLater(root.scan)
            onNameChanged: Qt.callLater(root.scan)
            onDesktopsChanged: Qt.callLater(root.scan)
        }
        onObjectAdded: Qt.callLater(root.scan)
        onObjectRemoved: Qt.callLater(root.scan)
    }
    compactRepresentation: Item {
        readonly property int full: row.implicitWidth + 190
        implicitWidth: full
        Layout.minimumWidth: full; Layout.preferredWidth: full; Layout.maximumWidth: full
        WheelHandler { onWheel: e => root.step(e.angleDelta.y < 0 ? 1 : -1) }
        Rectangle {
            id: pill
            anchors.verticalCenter: parent.verticalCenter
            width: row.implicitWidth; height: 30; radius: 15; color: "#2a141a"
            Rectangle {
                x: root.current * 30 + 2; y: 2; width: 26; height: 26; radius: 13; color: "#dc143c"
                Behavior on x { NumberAnimation { duration: 520; easing.type: Easing.OutBack } }
            }
            Row {
                id: row
                Repeater {
                    model: vd.desktopIds
                    Item {
                        required property var modelData
                        required property int index
                        width: 30; height: 30
                        Text {
                            anchors.centerIn: parent; text: parent.index + 1; font.pixelSize: 13; font.bold: parent.index === root.current
                            color: parent.index === root.current ? "#ffffff" : root.occupied[parent.modelData] ? "#ff8095" : "#6f565c"
                        }
                        MouseArea { anchors.fill: parent; onClicked: root.go(parent.index) }
                    }
                }
            }
        }
        Row {
            anchors.left: pill.right; anchors.leftMargin: 10; anchors.verticalCenter: parent.verticalCenter; spacing: 6
            HoverHandler { onHoveredChanged: root.overTitle = hovered }
            Kirigami.Icon { source: root.icon; width: 20; height: 20 }
            Text { width: 150; elide: Text.ElideRight; text: root.title || "Desktop"; color: "#e3a6b1"; font.pixelSize: 13; anchors.verticalCenter: parent.verticalCenter }
        }
    }
    fullRepresentation: ColumnLayout {
        Layout.preferredWidth: 320; Layout.preferredHeight: 110
        Layout.minimumWidth: 320; Layout.minimumHeight: 110; Layout.maximumHeight: 110
        spacing: 10
        HoverHandler { onHoveredChanged: root.overPopup = hovered }
        Text { Layout.fillWidth: true; Layout.margins: 6; text: root.winTitle; textFormat: Text.PlainText; elide: Text.ElideRight; color: "#f5e9eb"; font.pixelSize: 14 }
        RowLayout {
            Layout.fillWidth: true; spacing: 6
            Repeater {
                model: ["Minimize", "Maximize", "Close"]
                Rectangle {
                    required property string modelData
                    required property int index
                    Layout.fillWidth: true; implicitHeight: 38; radius: 19
                    color: hit.containsMouse ? "#dc143c" : "#2a141a"
                    Behavior on color { ColorAnimation { duration: 350 } }
                    Text { anchors.centerIn: parent; text: parent.modelData; color: "#f5e9eb" }
                    MouseArea { id: hit; anchors.fill: parent; hoverEnabled: true; onClicked: root.act(parent.index) }
                }
            }
        }
    }
}
