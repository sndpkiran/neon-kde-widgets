import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page

    property string cfg_metricOrder
    property string cfg_metricOrderDefault

    readonly property var defaultOrder: ["cpu", "cpuClock", "cpuTemp", "ram", "swap", "gpuUsage", "gpuClock", "gpuTemp",
                                         "gpuPower", "gpuVram", "netDown", "netUp", "diskRead", "diskWrite", "disk"]
    readonly property var names: ({
        cpu: i18n("CPU usage"), cpuClock: i18n("CPU clock"), ram: i18n("RAM"), swap: i18n("Swap"), cpuTemp: i18n("CPU temperature"),
        gpuUsage: i18n("GPU usage"), gpuTemp: i18n("GPU temperature"), gpuPower: i18n("GPU power"),
        gpuClock: i18n("GPU clock"), gpuVram: i18n("GPU VRAM"), netDown: i18n("Network download"), netUp: i18n("Network upload"),
        diskRead: i18n("Disk read"), diskWrite: i18n("Disk write"), disk: i18n("Disk space")
    })
    property bool saving: false

    // Same merge as the widget: metrics missing from a saved order go after their default neighbor
    function mergeOrder(savedText) {
        const o = [...new Set(String(savedText || "").split(",").filter(k => defaultOrder.includes(k)))];
        defaultOrder.forEach((k, i) => {
            if (!o.includes(k))
                o.splice(i > 0 ? o.indexOf(defaultOrder[i - 1]) + 1 : 0, 0, k);
        });
        return o;
    }
    function load() {
        orderModel.clear();
        for (const k of mergeOrder(cfg_metricOrder))
            orderModel.append({ key: k });
    }
    function save() {
        const o = [];
        for (let i = 0; i < orderModel.count; i++)
            o.push(orderModel.get(i).key);
        saving = true;
        cfg_metricOrder = o.join(",");
        saving = false;
    }
    onCfg_metricOrderChanged: if (!saving) load()
    Component.onCompleted: load()

    ListModel { id: orderModel }

    footer: QQC2.Control {
        padding: Kirigami.Units.largeSpacing
        contentItem: RowLayout {
            Item { Layout.fillWidth: true }
            QQC2.Button {
                text: i18n("Reset to Defaults")
                icon.name: "edit-reset"
                enabled: page.cfg_metricOrder !== "" && page.cfg_metricOrder !== page.defaultOrder.join(",")
                onClicked: page.cfg_metricOrder = page.cfg_metricOrderDefault
            }
        }
    }

    ColumnLayout {
        spacing: Kirigami.Units.smallSpacing

        QQC2.Label {
            Layout.fillWidth: true
            Layout.bottomMargin: Kirigami.Units.largeSpacing
            text: i18n("Drag items to change their order on the widget and in the panel. Items turned off on the Sensors page keep their place.")
            wrapMode: Text.WordWrap
        }

        ListView {
            id: list
            Layout.fillWidth: true
            implicitHeight: contentHeight
            interactive: false
            model: orderModel
            moveDisplaced: Transition {
                YAnimator { duration: Kirigami.Units.longDuration; easing.type: Easing.InOutQuad }
            }

            delegate: Item {
                id: delegateRoot
                width: ListView.view.width
                implicitHeight: entry.implicitHeight

                QQC2.ItemDelegate {
                    id: entry
                    width: delegateRoot.width
                    hoverEnabled: false
                    down: false
                    contentItem: RowLayout {
                        Kirigami.ListItemDragHandle {
                            listItem: entry
                            listView: list
                            onMoveRequested: (oldIndex, newIndex) => orderModel.move(oldIndex, newIndex, 1)
                            onDropped: page.save()
                        }
                        QQC2.Label {
                            Layout.fillWidth: true
                            text: page.names[model.key]
                        }
                    }
                }
            }
        }
    }
}
