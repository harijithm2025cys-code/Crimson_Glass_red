import QtQuick
import QtQuick.Layouts
import org.kde.ksysguard.sensors as Sensors
Card {
    title: "Hardware"
    Sensors.Sensor { id: cpu; sensorId: "cpu/all/usage" }
    Sensors.Sensor { id: temp; sensorId: "cpu/all/averageTemperature" }
    Sensors.Sensor { id: ram; sensorId: "memory/physical/usedPercent" }
    Sensors.Sensor { id: disk; sensorId: "disk/all/usedPercent" }
    Sensors.Sensor { id: down; sensorId: "network/all/download" }
    Sensors.Sensor { id: up; sensorId: "network/all/upload" }
    Meter { name: "CPU"; value: Number(cpu.value) || 0; extra: temp.value > 0 ? Math.round(temp.value) + "°C" : "" }
    Meter { name: "Memory"; value: Number(ram.value) || 0 }
    Meter { name: "Storage"; value: Number(disk.value) || 0 }
    Label { text: "↓ " + (down.formattedValue || "–") + "   ↑ " + (up.formattedValue || "–") }
}
