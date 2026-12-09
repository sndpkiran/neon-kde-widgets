import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
        name: i18n("Clock")
        icon: "preferences-system-time"
        source: "configClock.qml"
    }
    ConfigCategory {
        name: i18n("Time Zones")
        icon: "globe"
        source: "configTimeZones.qml"
    }
    ConfigCategory {
        name: i18n("Appearance")
        icon: "preferences-desktop-color"
        source: "configAppearance.qml"
    }
}
