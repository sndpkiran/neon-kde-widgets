import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.ScrollViewKCM {
    id: page

    property var cfg_selectedTimeZones: ["Local"]
    property string cfg_lastSelectedTimezone: "Local"
    property alias cfg_wheelChangesTimezone: wheelChangesTimezone.checked
    property alias cfg_glitchOnZoneSwitch: glitchOnZoneSwitch.checked

    // ---- reset to defaults ----
    // Plasma passes each setting's default value to the page as cfg_<name>Default.
    readonly property var settingKeys: ["selectedTimeZones", "lastSelectedTimezone", "wheelChangesTimezone", "glitchOnZoneSwitch"]
    property var cfg_selectedTimeZonesDefault
    property var cfg_lastSelectedTimezoneDefault
    property var cfg_wheelChangesTimezoneDefault
    property var cfg_glitchOnZoneSwitchDefault
    readonly property bool allDefault: settingKeys.every(k =>
        page["cfg_" + k + "Default"] === undefined
        || String(page["cfg_" + k]) === String(page["cfg_" + k + "Default"]))

    function resetToDefaults() {
        for (const k of settingKeys) {
            const d = page["cfg_" + k + "Default"];
            if (d !== undefined)
                page["cfg_" + k] = d;
        }
    }

    readonly property bool listAvailable: listLoader.status === Loader.Ready

    readonly property var localInfo: localSource.status === Loader.Ready ? localSource.item.zoneInfo["Local"] : undefined

    readonly property string localCity: localInfo ? String(localInfo["Timezone City"] || "").replace(/_/g, " ") : ""

    function utcOffset(seconds) {
        const m = Math.round(seconds / 60);
        if (m === 0) return "UTC";
        const a = Math.abs(m), p = n => (n < 10 ? "0" : "") + n;
        return "UTC" + (m > 0 ? "+" : "-") + p(Math.floor(a / 60)) + ":" + p(a % 60);
    }

    function isSelected(id) { return (cfg_selectedTimeZones || []).indexOf(id) >= 0; }
    function setSelected(id, on) {
        const zones = ["Local"].concat((cfg_selectedTimeZones || []).filter(z => z !== "Local" && z !== id));
        if (on)
            zones.push(id);
        cfg_selectedTimeZones = zones;
        if (!on && cfg_lastSelectedTimezone === id)
            cfg_lastSelectedTimezone = "Local";
    }
    function moveZone(id, step) {
        const zones = ["Local"].concat((cfg_selectedTimeZones || []).filter(z => z !== "Local"));
        const i = zones.indexOf(id), j = i + step;
        if (i < 1 || j < 1 || j >= zones.length)
            return;
        [zones[i], zones[j]] = [zones[j], zones[i]];
        cfg_selectedTimeZones = zones;
    }
    function zonePosition(id) {
        return ["Local"].concat((cfg_selectedTimeZones || []).filter(z => z !== "Local")).indexOf(id);
    }

    // list clicks move the map without filling in the search
    property bool mapFromList: false
    function showOnMap(id) {
        if (!mapLoader.item || id === "Local")
            return;
        mapFromList = true;
        mapLoader.item.selectedTimeZone = id;
        mapFromList = false;
    }

    header: ColumnLayout {
        spacing: Kirigami.Units.smallSpacing

        Loader {
            id: localSource
            visible: false
            source: "TimeSource.qml"
            onLoaded: item.zones = ["Local"]
        }
        Loader {
            id: listLoader
            visible: false
            source: "TimeZoneList.qml"
        }
        Binding {
            target: listLoader.item
            when: page.listAvailable
            property: "filterString"
            value: search.text
        }
        Binding {
            target: listLoader.item
            when: page.listAvailable
            property: "selected"
            value: page.cfg_selectedTimeZones
        }

        Loader {
            id: mapLoader
            Layout.fillWidth: true
            Layout.preferredHeight: Kirigami.Units.gridUnit * 13
            // the map adds zones through the list, so it needs the list
            active: page.listAvailable
            visible: status === Loader.Ready
            source: "TimeZoneMap.qml"
        }
        Connections {
            target: mapLoader.item
            ignoreUnknownSignals: true
            function onSelectedTimeZoneChanged() {
                const id = mapLoader.item.selectedTimeZone;
                if (!page.mapFromList && id)
                    search.text = id.split("/").pop().replace(/_/g, " ");
            }
        }

        QQC2.Label {
            Layout.fillWidth: true
            Layout.margins: Kirigami.Units.smallSpacing
            visible: page.listAvailable
            wrapMode: Text.Wrap
            text: mapLoader.visible
                  ? i18n("Click the map or search to add time zones, then pick which one to show on the clock. Your system time zone is always in the list.")
                  : i18n("Search to add time zones, then pick which one to show on the clock. Your system time zone is always in the list.")
        }
        Kirigami.SearchField {
            id: search
            Layout.fillWidth: true
            visible: page.listAvailable
            placeholderText: i18n("Search time zones…")
            onTextChanged: if (text === "") page.showOnMap("")
        }
    }

    view: ListView {
        id: list
        clip: true
        reuseItems: true
        model: page.listAvailable ? listLoader.item.rows : []

        delegate: Loader {
            id: slot
            required property var modelData
            width: ListView.view.width
            sourceComponent: modelData.header ? headerRow : modelData.empty ? emptyRow : zoneRow

            Component {
                id: headerRow
                Kirigami.ListSectionHeader {
                    text: slot.modelData.header === "results" ? i18n("Search results") : i18n("Your time zones")
                }
            }
            Component {
                id: emptyRow
                QQC2.Label {
                    padding: Kirigami.Units.largeSpacing
                    opacity: 0.7
                    text: i18n("No matching time zones")
                }
            }
            Component {
                id: zoneRow
                QQC2.ItemDelegate {
                    id: row
                    readonly property var modelData: slot.modelData
                    readonly property bool chosen: page.isSelected(modelData.timeZoneId) || modelData.isLocal
                    hoverEnabled: false
                    down: false
                    onClicked: page.showOnMap(row.modelData.timeZoneId)

                    readonly property var info: offsetSource.status === Loader.Ready
                                                ? offsetSource.item.zoneInfo[modelData.timeZoneId] : undefined
                    readonly property string offset: info ? page.utcOffset(info["Offset"]) : ""
                    Loader {
                        id: offsetSource
                        visible: false
                        source: "TimeSource.qml"
                    }
                    Binding {
                        target: offsetSource.item
                        when: offsetSource.status === Loader.Ready
                        property: "zones"
                        value: [row.modelData.timeZoneId]
                    }

                    contentItem: RowLayout {
                        spacing: Kirigami.Units.largeSpacing

                        QQC2.CheckBox {
                            checked: row.chosen
                            enabled: !row.modelData.isLocal
                            onToggled: page.setSelected(row.modelData.timeZoneId, checked)
                            QQC2.ToolTip.text: i18n("Add to the clock's time zones")
                            QQC2.ToolTip.visible: hovered && enabled
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0
                            QQC2.Label {
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                                text: row.modelData.isLocal ? (page.localCity || i18n("System time zone")) : row.modelData.city
                            }
                            QQC2.Label {
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                                font: Kirigami.Theme.smallFont
                                opacity: 0.7
                                visible: text !== ""
                                readonly property string label: !row.modelData.isLocal ? row.modelData.region
                                      : page.localCity ? i18n("System time zone") : i18n("Follows your system settings")
                                // no "UTC" under the UTC zone itself
                                text: !row.offset ? label : label ? i18n("%1 (%2)", label, row.offset)
                                      : row.offset === row.modelData.city ? "" : row.offset
                            }
                        }
                        // hidden but kept on the system zone row, so the columns line up
                        QQC2.ToolButton {
                            visible: !row.modelData.inResults
                            opacity: row.modelData.isLocal ? 0 : 1
                            enabled: !row.modelData.isLocal && page.zonePosition(row.modelData.timeZoneId) > 1
                            icon.name: "arrow-up"
                            text: i18n("Move up")
                            display: QQC2.AbstractButton.IconOnly
                            onClicked: page.moveZone(row.modelData.timeZoneId, -1)
                            QQC2.ToolTip.text: text
                            QQC2.ToolTip.visible: hovered
                        }
                        QQC2.ToolButton {
                            visible: !row.modelData.inResults
                            opacity: row.modelData.isLocal ? 0 : 1
                            enabled: !row.modelData.isLocal
                                     && page.zonePosition(row.modelData.timeZoneId) < page.cfg_selectedTimeZones.length - 1
                            icon.name: "arrow-down"
                            text: i18n("Move down")
                            display: QQC2.AbstractButton.IconOnly
                            onClicked: page.moveZone(row.modelData.timeZoneId, 1)
                            QQC2.ToolTip.text: text
                            QQC2.ToolTip.visible: hovered
                        }
                        QQC2.RadioButton {
                            text: i18n("Show on clock")
                            visible: !row.modelData.inResults
                            enabled: row.chosen
                            checked: page.cfg_lastSelectedTimezone === row.modelData.timeZoneId
                            onToggled: page.cfg_lastSelectedTimezone = row.modelData.timeZoneId
                        }
                    }
                }
            }
        }

        Kirigami.PlaceholderMessage {
            anchors.centerIn: parent
            width: parent.width - Kirigami.Units.gridUnit * 4
            visible: !page.listAvailable
            icon.name: "globe"
            text: i18n("The time zone list isn't available on this version of Plasma")
            explanation: i18n("The clock keeps showing your system time zone, and any time zones added before still work.")
        }
    }

    footer: ColumnLayout {
        QQC2.CheckBox {
            id: wheelChangesTimezone
            Layout.margins: Kirigami.Units.smallSpacing
            text: i18n("Switch time zone by scrolling over the clock")
        }
        QQC2.CheckBox {
            id: glitchOnZoneSwitch
            Layout.leftMargin: Kirigami.Units.gridUnit * 1.5
            enabled: wheelChangesTimezone.checked
            text: i18n("Glitch when switching")
        }
        RowLayout {
            Layout.margins: Kirigami.Units.smallSpacing
            Item { Layout.fillWidth: true }
            QQC2.Button {
                text: i18n("Reset to Defaults")
                icon.name: "edit-reset"
                enabled: !page.allDefault
                onClicked: page.resetToDefaults()
            }
        }
    }
}
