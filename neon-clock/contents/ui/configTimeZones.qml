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

    // empty without a time source
    readonly property var localInfo: localSource.status === Loader.Ready ? localSource.item.zoneInfo["Local"] : undefined

    readonly property string localCity: localInfo ? String(localInfo["Timezone City"] || "").replace(/_/g, " ") : ""

    function isSelected(id) { return (cfg_selectedTimeZones || []).indexOf(id) >= 0; }
    function setSelected(id, on) {
        // the system zone always stays in the list
        const zones = ["Local"].concat((cfg_selectedTimeZones || []).filter(z => z !== "Local" && z !== id));
        if (on)
            zones.push(id);
        cfg_selectedTimeZones = zones;
        if (!on && cfg_lastSelectedTimezone === id)
            cfg_lastSelectedTimezone = "Local";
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
                  ? i18n("Click the map or search to add time zones. The clock shows the one picked under \"Show\"; your system time zone is always in the list.")
                  : i18n("Search to add time zones. The clock shows the one picked under \"Show\"; your system time zone is always in the list.")
        }
        Kirigami.SearchField {
            id: search
            Layout.fillWidth: true
            visible: page.listAvailable
            placeholderText: i18n("Search time zones…")
        }
    }

    view: ListView {
        id: list
        clip: true
        reuseItems: true
        model: page.listAvailable ? listLoader.item.rows : []

        delegate: QQC2.ItemDelegate {
            id: row
            required property var modelData
            readonly property bool chosen: page.isSelected(modelData.timeZoneId) || modelData.isLocal
            width: ListView.view.width
            hoverEnabled: false
            down: false
            onClicked: page.showOnMap(row.modelData.timeZoneId)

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
                        text: !row.modelData.isLocal ? row.modelData.region
                              : page.localCity ? i18n("System time zone") : i18n("Follows your system settings")
                    }
                }
                QQC2.RadioButton {
                    text: i18n("Show")
                    enabled: row.chosen
                    checked: page.cfg_lastSelectedTimezone === row.modelData.timeZoneId
                    onToggled: page.cfg_lastSelectedTimezone = row.modelData.timeZoneId
                }
            }
        }

        Kirigami.PlaceholderMessage {
            anchors.centerIn: parent
            width: parent.width - Kirigami.Units.gridUnit * 4
            visible: list.count === 0
            icon.name: page.listAvailable ? "" : "globe"
            text: page.listAvailable ? i18n("No matching time zones")
                                     : i18n("The time zone list isn't available on this version of Plasma")
            explanation: page.listAvailable ? ""
                         : i18n("The clock keeps showing your system time zone, and any time zones added before still work.")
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
