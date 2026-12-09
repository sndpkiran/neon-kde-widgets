import QtQuick
import org.kde.plasma.workspace.timezoneselector as TimeZoneSelector

// Own file, loaded with a Loader, as the module may be missing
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

    readonly property var rows: {
        const chosen = ["Local"].concat(selected.filter(id => id !== "Local")).map(rowFor);
        const f = filterString.trim().toLowerCase();
        if (f === "")
            return chosen;
        const matches = allRows.filter(r => r.city.toLowerCase().includes(f) || r.region.toLowerCase().includes(f)
                                            || r.timeZoneId.toLowerCase().includes(f))
                               .map(r => Object.assign({ inResults: true }, r));
        return [{ header: "results" }].concat(matches.length ? matches : [{ empty: true }],
                                               [{ header: "chosen" }], chosen);
    }
}
