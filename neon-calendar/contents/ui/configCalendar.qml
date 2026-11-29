import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page

    property int cfg_firstDayOfWeek
    property string cfg_layoutTier
    property alias cfg_showMonthNav: showMonthNav.checked
    property alias cfg_showWeekNumbers: showWeekNumbers.checked
    property alias cfg_highlightWeekends: highlightWeekends.checked
    property alias cfg_showOtherMonths: showOtherMonths.checked
    property alias cfg_showFooter: showFooter.checked
    property alias cfg_glitchOnChange: glitchOnChange.checked

    // ---- reset to defaults ----
    // Plasma passes each setting's default value to the page as cfg_<name>Default.
    readonly property var settingKeys: ["firstDayOfWeek", "showMonthNav", "showWeekNumbers", "highlightWeekends", "showOtherMonths", "showFooter", "glitchOnChange"]
    property var cfg_firstDayOfWeekDefault
    property var cfg_showMonthNavDefault
    property var cfg_showWeekNumbersDefault
    property var cfg_highlightWeekendsDefault
    property var cfg_showOtherMonthsDefault
    property var cfg_showFooterDefault
    property var cfg_glitchOnChangeDefault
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

    header: Kirigami.InlineMessage {
        visible: page.cfg_layoutTier === "tiny"
        type: Kirigami.MessageType.Information
        position: Kirigami.InlineMessage.Position.Header
        text: i18n("The widget is small right now, so it shows only today's date. These settings take effect when you make it bigger.")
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

    // Combo box order: system setting, then Monday ... Sunday (stored as 0 = Sunday ... 6 = Saturday)
    readonly property var dayValues: [-1, 1, 2, 3, 4, 5, 6, 0]

    Kirigami.FormLayout {
        QQC2.ComboBox {
            id: firstDayBox
            Kirigami.FormData.label: i18n("First day of week:")
            model: [i18n("System setting (%1)", Qt.locale().dayName(Qt.locale().firstDayOfWeek, Locale.LongFormat))]
                   .concat(page.dayValues.slice(1).map(d => Qt.locale().dayName(d, Locale.LongFormat)))
            readonly property int savedIndex: Math.max(0, page.dayValues.indexOf(page.cfg_firstDayOfWeek))
            currentIndex: savedIndex
            onActivated: index => {
                page.cfg_firstDayOfWeek = page.dayValues[index];
                currentIndex = Qt.binding(() => firstDayBox.savedIndex);
            }
        }

        Item { Kirigami.FormData.isSection: true }

        QQC2.CheckBox {
            id: showMonthNav
            Kirigami.FormData.label: i18n("Show:")
            text: i18n("Month name with previous / next buttons")
        }
        QQC2.CheckBox {
            id: showWeekNumbers
            text: i18n("Week numbers")
        }
        QQC2.CheckBox {
            id: highlightWeekends
            text: i18n("Weekends in the accent color")
        }
        QQC2.CheckBox {
            id: showOtherMonths
            text: i18n("Days from the previous and next month")
        }
        QQC2.CheckBox {
            id: showFooter
            text: i18n("Date line (picked day and days from today)")
        }
        QQC2.CheckBox {
            id: glitchOnChange
            Kirigami.FormData.label: i18n("Effects:")
            enabled: showMonthNav.checked     // only plays while the month line is shown
            text: i18n("Glitch when the month changes")
        }

        Item { Kirigami.FormData.isSection: true }

        QQC2.Label {
            text: i18n("Click a day to see its date and how many days it is from today; click it again to go back to today. Scroll over the days or use the arrow buttons to change month; click the month name to return to the current month. Scrolling is off while the month name is hidden.")
            font: Kirigami.Theme.smallFont
            opacity: 0.7
            wrapMode: Text.WordWrap
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
        }
    }
}
