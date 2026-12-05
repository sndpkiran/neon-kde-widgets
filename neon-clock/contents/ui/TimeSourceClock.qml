import QtQuick
import org.kde.plasma.clock as PlasmaClock

// Zone offsets, abbreviations and cities from Plasma's clock module (same shape as TimeSourceLegacy.qml)
Item {
    id: root

    property var zones: []
    // bumped when clocks change and once a minute, to pick up DST changes
    property int revision: 0

    readonly property var zoneInfo: {
        const info = { revision: revision };   // reading revision makes this re-run when it changes
        delete info.revision;
        for (let i = 0; i < clocks.count; i++) {
            const c = clocks.objectAt(i);
            if (!c || !c.valid)
                continue;
            const m = /UTC([+-])(\d\d):(\d\d)/.exec(c.timeZoneOffset);
            const offset = m ? (m[1] === "-" ? -1 : 1) * (Number(m[2]) * 3600 + Number(m[3]) * 60) : 0;
            info[root.zones[i]] = {
                "Offset": offset,
                "Timezone Abbreviation": c.timeZoneCode,
                "Timezone City": String(c.timeZone).split("/").pop()
            };
        }
        return info;
    }

    Instantiator {
        id: clocks
        model: root.zones
        delegate: PlasmaClock.Clock {
            required property string modelData
            timeZone: modelData === "Local" ? "" : modelData
        }
        onObjectAdded: root.revision++
        onObjectRemoved: root.revision++
    }
    Timer {
        interval: 60000
        running: root.zones.length > 0
        repeat: true
        onTriggered: root.revision++
    }
}
