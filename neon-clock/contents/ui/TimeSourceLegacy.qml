import QtQuick
import org.kde.plasma.plasma5support as P5Support

// Backup for Plasma versions without org.kde.plasma.clock
Item {
    id: root

    property var zones: []
    readonly property var zoneInfo: source.data

    P5Support.DataSource {
        id: source
        engine: "time"
        connectedSources: root.zones
        interval: 60000
    }
}
