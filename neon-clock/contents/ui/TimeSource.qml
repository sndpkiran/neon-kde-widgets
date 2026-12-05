import QtQuick

Item {
    id: root

    property var zones: []
    readonly property bool available: backend.status === Loader.Ready
    readonly property var zoneInfo: available ? backend.item.zoneInfo : ({})

    Loader {
        id: backend
        source: "TimeSourceClock.qml"
        onStatusChanged: {
            if (status === Loader.Error && String(source).indexOf("TimeSourceClock") >= 0)
                source = "TimeSourceLegacy.qml";
        }
    }
    Binding {
        target: backend.item
        when: root.available
        property: "zones"
        value: root.zones
    }
}
