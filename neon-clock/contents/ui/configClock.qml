import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.plasma.plasmoid

KCM.SimpleKCM {
    id: page

    property alias cfg_use24Hour: use24Hour.checked
    property alias cfg_showSeconds: showSeconds.checked
    property alias cfg_showHeader: showHeader.checked
    property alias cfg_headerTitle: headerTitle.checked
    property alias cfg_headerCity: headerCity.checked
    property alias cfg_headerTimezone: headerTimezone.checked
    property alias cfg_headerHexStamp: headerHexStamp.checked
    property alias cfg_showDate: showDate.checked
    property alias cfg_footerDate: footerDate.checked
    property alias cfg_footerTimezone: footerTimezone.checked
    property alias cfg_footerCalendar: footerCalendar.checked
    property alias cfg_timezoneStyle: timezoneStyle.currentIndex
    property var cfg_hiddenBySize: []   // written by the widget

    // ---- reset to defaults ----
    // Plasma passes each setting's default value to the page as cfg_<name>Default.
    readonly property var settingKeys: ["use24Hour", "showSeconds", "showHeader", "headerTitle", "headerCity", "headerTimezone", "headerHexStamp", "showDate", "footerDate", "footerTimezone", "footerCalendar", "timezoneStyle"]
    property var cfg_use24HourDefault
    property var cfg_showSecondsDefault
    property var cfg_showHeaderDefault
    property var cfg_headerTitleDefault
    property var cfg_headerCityDefault
    property var cfg_headerTimezoneDefault
    property var cfg_headerHexStampDefault
    property var cfg_showDateDefault
    property var cfg_footerDateDefault
    property var cfg_footerTimezoneDefault
    property var cfg_footerCalendarDefault
    property var cfg_timezoneStyleDefault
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

    footer: QQC2.Control {
        padding: Kirigami.Units.largeSpacing
        contentItem: RowLayout {
            Item { Layout.fillWidth: true }
            QQC2.Button {
                text: i18n("Reset to Defaults")
                icon.name: "edit-reset"
                enabled: !page.allDefault
                onClicked: page.resetToDefaults()
            }
        }
    }

    // dropdown examples use the user's own zone
    readonly property string zoneOffset: {
        const m = -new Date().getTimezoneOffset();
        if (m === 0) return "UTC";
        const a = Math.abs(m);
        const p = n => (n < 10 ? "0" : "") + n;
        return "UTC" + (m > 0 ? "+" : "-") + p(Math.floor(a / 60)) + ":" + p(a % 60);
    }
    readonly property string zoneAbbrev: {
        const t = Qt.formatTime(new Date(), "t");
        return /^[A-Za-z]+$/.test(t) ? t.toUpperCase() : "";
    }

    // live config, so hints update while this page is open; falls back to cfg_hiddenBySize
    readonly property var liveHiddenBySize: {
        try {
            return Plasmoid.configuration.hiddenBySize;
        } catch (e) {
            return undefined;
        }
    }
    function hiddenBySize(key) {
        const list = liveHiddenBySize !== undefined ? liveHiddenBySize : cfg_hiddenBySize;
        return (list || []).indexOf(key) >= 0;
    }

    // inline components can't see `page`, so visibility is set where it's used
    component SizeHint: QQC2.Label {
        text: i18n("Hidden: not enough space")
        font: Kirigami.Theme.smallFont
        opacity: 0.7
    }

    Kirigami.FormLayout {
        QQC2.CheckBox {
            id: use24Hour
            Kirigami.FormData.label: i18n("Time:")
            text: i18n("24-hour format")
        }
        QQC2.CheckBox {
            id: showSeconds
            text: i18n("Show seconds")
        }

        Item { Kirigami.FormData.isSection: true }

        QQC2.CheckBox {
            id: showHeader
            Kirigami.FormData.label: i18n("Header:")
            text: i18n("Show header")
        }
        RowLayout {
            enabled: showHeader.checked
            QQC2.CheckBox {
                id: headerTitle
                text: i18n("Title (SYS.CHRONO)")
            }
            SizeHint { visible: page.hiddenBySize("headerTitle") }
        }
        RowLayout {
            enabled: showHeader.checked
            QQC2.CheckBox {
                id: headerCity
                text: i18n("City")
            }
            SizeHint { visible: page.hiddenBySize("headerCity") }
        }
        RowLayout {
            enabled: showHeader.checked
            QQC2.CheckBox {
                id: headerTimezone
                text: i18n("Time zone")
            }
            SizeHint { visible: page.hiddenBySize("headerTimezone") }
        }
        RowLayout {
            enabled: showHeader.checked
            QQC2.CheckBox {
                id: headerHexStamp
                text: i18n("Hex timestamp")
            }
            SizeHint { visible: page.hiddenBySize("headerHexStamp") }
        }

        Item { Kirigami.FormData.isSection: true }

        QQC2.CheckBox {
            id: showDate
            Kirigami.FormData.label: i18n("Footer:")
            text: i18n("Show footer")
        }
        QQC2.CheckBox {
            id: footerDate
            enabled: showDate.checked
            text: i18n("Date")
        }
        RowLayout {
            enabled: showDate.checked
            QQC2.CheckBox {
                id: footerTimezone
                text: i18n("Time zone")
            }
            SizeHint { visible: page.hiddenBySize("footerTimezone") }
        }
        RowLayout {
            enabled: showDate.checked
            QQC2.CheckBox {
                id: footerCalendar
                text: i18n("Week / day of year")
            }
            SizeHint { visible: page.hiddenBySize("footerCalendar") }
        }

        Item { Kirigami.FormData.isSection: true }

        QQC2.ComboBox {
            id: timezoneStyle
            Kirigami.FormData.label: i18n("Time zone style:")
            enabled: (showHeader.checked && headerTimezone.checked)
                     || (showDate.checked && footerTimezone.checked)
            model: [i18n("UTC offset (%1)", page.zoneOffset),
                    page.zoneAbbrev ? i18n("Abbreviation (%1)", page.zoneAbbrev)
                                    : i18n("Abbreviation (not available)")]
        }
        QQC2.Label {
            visible: !page.zoneAbbrev
            enabled: timezoneStyle.enabled
            Layout.maximumWidth: Kirigami.Units.gridUnit * 16
            wrapMode: Text.Wrap
            font: Kirigami.Theme.smallFont
            text: i18n("Some time zones don't have an abbreviation. The UTC offset is shown instead.")
        }
    }
}
