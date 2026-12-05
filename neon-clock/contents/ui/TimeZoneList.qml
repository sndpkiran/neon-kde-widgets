import QtQuick
import org.kde.plasma.workspace.timezoneselector as TimeZoneSelector

// Time Zones tab rows from Plasma's public zone ID list (loaded with a Loader, as it may be missing)
Item {
    id: root

    property string filterString
    property var selected: []

    function rowFor(id) {
        if (id === "Local")
            return { timeZoneId: id, city: "", region: "", isLocal: true };
        const parts = id.split("/");
        return {
            timeZoneId: id,
            city: parts.pop().replace(/_/g, " "),
            region: parts.join(" / ").replace(/_/g, " "),
            isLocal: false
        };
    }

    // Region/City zones plus UTC; legacy names like "CET" or "Etc/GMT+5" are left out
    readonly property var allRows: TimeZoneSelector.TimeZoneUtils.availableTimeZoneIds()
        .map(String)
        .filter(id => id === "UTC" || (id.indexOf("/") > 0 && !id.startsWith("Etc/")))
        .map(rowFor)

    // without a search, only the chosen zones (system zone first); with one, every match
    readonly property var rows: {
        const f = filterString.trim().toLowerCase();
        if (f === "")
            return ["Local"].concat(selected.filter(id => id !== "Local")).map(rowFor);
        return allRows.filter(r => r.city.toLowerCase().includes(f) || r.region.toLowerCase().includes(f)
                                   || r.timeZoneId.toLowerCase().includes(f));
    }
}
