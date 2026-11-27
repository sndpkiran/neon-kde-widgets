import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
        name: i18n("Sensors")
        icon: "utilities-system-monitor"
        source: "configSensors.qml"
    }
    ConfigCategory {
        name: i18n("Order")
        icon: "view-sort"
        source: "configOrder.qml"
    }
    ConfigCategory {
        name: i18n("Appearance")
        icon: "preferences-desktop-color"
        source: "configAppearance.qml"
    }
}
