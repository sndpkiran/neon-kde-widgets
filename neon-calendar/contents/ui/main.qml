import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import QtQuick.Effects
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    // ---------- configuration ----------
    readonly property int firstDay: Plasmoid.configuration.firstDayOfWeek >= 0
                                    ? Plasmoid.configuration.firstDayOfWeek
                                    : Qt.locale().firstDayOfWeek
    readonly property bool showMonthNav: Plasmoid.configuration.showMonthNav
    readonly property bool showWeekNumbers: Plasmoid.configuration.showWeekNumbers
    readonly property bool highlightWeekends: Plasmoid.configuration.highlightWeekends
    readonly property bool showOtherMonths: Plasmoid.configuration.showOtherMonths
    readonly property bool showFooter: Plasmoid.configuration.showFooter
    readonly property bool glitchOnChange: Plasmoid.configuration.glitchOnChange
    readonly property bool glowEnabled: Plasmoid.configuration.glow
    readonly property bool scanlinesEnabled: Plasmoid.configuration.scanlines
    readonly property bool sweepEnabled: Plasmoid.configuration.scanSweep
    readonly property color primary: Plasmoid.configuration.primaryColor
    readonly property color accent: Plasmoid.configuration.accentColor
    readonly property color highlight: "#fcee0a"
    readonly property color ink: "#05050c"          // text on a filled neon cell
    readonly property real backgroundAlpha: Plasmoid.configuration.backgroundOpacity / 100
    // Holo style: corner brackets + soft fading backdrop instead of a solid box
    readonly property bool holo: Plasmoid.configuration.style === 1
    readonly property bool borderEnabled: Plasmoid.configuration.showBorder
    readonly property bool headerEnabled: Plasmoid.configuration.showHeader
    readonly property string fontFamily: Plasmoid.configuration.fontFamily || "monospace"

    readonly property bool inPanel: Plasmoid.formFactor === PlasmaCore.Types.Horizontal
                                 || Plasmoid.formFactor === PlasmaCore.Types.Vertical
    readonly property bool fullShown: !inPanel || expanded

    // ---------- calendar state ----------
    property date today: midnight(new Date())
    property int viewYear: today.getFullYear()
    property int viewMonth: today.getMonth()          // 0..11
    property var picked: null                          // a clicked day, or null for today
    readonly property date focusDay: picked ? picked : today
    readonly property bool onTodayMonth: viewYear === today.getFullYear() && viewMonth === today.getMonth()

    // Weekend days follow the locale (Sunday = 0 ... Saturday = 6)
    readonly property var workDays: Qt.locale().weekDays
    // First cell of the 6-week grid
    readonly property date gridStart: {
        const first = new Date(viewYear, viewMonth, 1);
        return new Date(viewYear, viewMonth, 1 - (first.getDay() - firstDay + 7) % 7);
    }
    readonly property string monthTitle: Qt.locale().standaloneMonthName(viewMonth, Locale.LongFormat).toUpperCase()
                                         + " // " + viewYear

    // ---------- glitch state ----------
    property bool glitching: false
    property int glitchFrames: 0
    property real glitchX: 0      // horizontal jitter, in units of `u`

    function pad(n, width) {
        let s = String(n);
        while (s.length < width) s = "0" + s;
        return s;
    }
    function withAlpha(c, a) { return Qt.rgba(c.r, c.g, c.b, a); }
    function midnight(d) { return new Date(d.getFullYear(), d.getMonth(), d.getDate()); }
    function sameDay(a, b) {
        return a.getFullYear() === b.getFullYear() && a.getMonth() === b.getMonth() && a.getDate() === b.getDate();
    }
    function dayAt(i) { return new Date(gridStart.getFullYear(), gridStart.getMonth(), gridStart.getDate() + i); }
    function isWeekend(d) { return workDays.indexOf(d.getDay()) < 0; }
    function isoWeek(d) {
        const t = new Date(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()));
        const day = t.getUTCDay() || 7;
        t.setUTCDate(t.getUTCDate() + 4 - day);
        const yearStart = Date.UTC(t.getUTCFullYear(), 0, 1);
        return Math.ceil(((t - yearStart) / 86400000 + 1) / 7);
    }
    function dayOfYear(d) {
        return Math.round((Date.UTC(d.getFullYear(), d.getMonth(), d.getDate())
                           - Date.UTC(d.getFullYear(), 0, 0)) / 86400000);
    }
    // Whole days from today to d (negative in the past)
    function daysFromToday(d) {
        return Math.round((Date.UTC(d.getFullYear(), d.getMonth(), d.getDate())
                           - Date.UTC(today.getFullYear(), today.getMonth(), today.getDate())) / 86400000);
    }
    function relativeText(d) {
        const n = daysFromToday(d);
        return n === 0 ? "TODAY" : (n > 0 ? "T+" : "T-") + Math.abs(n) + "D";
    }
    function dateLine(d) {
        return Qt.formatDate(d, "ddd").toUpperCase() + " // " + Qt.formatDate(d, "dd.MMM.yyyy").toUpperCase();
    }

    function showMonth(year, month) {
        const d = new Date(year, month, 1);
        if (d.getFullYear() === viewYear && d.getMonth() === viewMonth)
            return;
        viewYear = d.getFullYear();
        viewMonth = d.getMonth();
        // no glitch while the month line is hidden: nothing there shows the month changing
        if (glitchOnChange && showMonthNav) {
            glitchFrames = 5;
            glitchBurst.restart();
        }
    }
    function shiftMonth(step) { showMonth(viewYear, viewMonth + step); }
    function goToday() {
        picked = null;
        showMonth(today.getFullYear(), today.getMonth());
    }
    function pick(d) {
        if (sameDay(d, today) || (picked && sameDay(d, picked))) {
            picked = null;
        } else {
            picked = d;
        }
        showMonth(d.getFullYear(), d.getMonth());
    }

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground | PlasmaCore.Types.ConfigurableBackground
    preferredRepresentation: inPanel ? compactRepresentation : fullRepresentation
    toolTipMainText: Qt.formatDate(today, Qt.locale().dateFormat(Locale.LongFormat))
    toolTipSubText: i18n("Week %1 · Day %2", isoWeek(today), dayOfYear(today))

    // Opening the popup starts on the current month
    onExpandedChanged: if (root.expanded) root.goToday()
    // without the month line there's no way back, so return to the current month
    onShowMonthNavChanged: if (!root.showMonthNav) root.goToday()

    // Checks for a new day once a minute; cheap, and also catches waking from sleep.
    Timer {
        interval: 60000
        running: true
        repeat: true
        onTriggered: {
            const d = root.midnight(new Date());
            if (!root.sameDay(d, root.today)) {
                const follow = root.onTodayMonth && !root.picked;
                root.today = d;
                if (follow)
                    root.showMonth(d.getFullYear(), d.getMonth());
            }
        }
    }

    Timer {
        id: glitchBurst
        interval: 55
        repeat: true
        onTriggered: {
            if (root.glitchFrames-- <= 0) {
                stop();
                root.glitching = false;
                root.glitchX = 0;
                return;
            }
            root.glitching = true;
            root.glitchX = (Math.random() - 0.5) * 0.8;
        }
    }

    // Note: inline components can't see ids from this file (like `root`),
    // so anything that depends on root is set where they're used.
    component HudLabel: Text {
        font.features: { "tnum": 1 }
        elide: Text.ElideRight
    }

    // Square button with a drawn arrow, same look as Neon Player's buttons
    component ArrowButton: Item {
        id: btn
        property bool forward: true
        property color tone: "cyan"
        signal clicked()

        Rectangle {
            anchors.fill: parent
            color: Qt.rgba(btn.tone.r, btn.tone.g, btn.tone.b,
                           mouse.pressed ? 0.35 : mouse.containsMouse ? 0.2 : 0)
            border.width: Math.max(1, btn.height * 0.05)
            border.color: Qt.rgba(btn.tone.r, btn.tone.g, btn.tone.b, mouse.containsMouse ? 0.9 : 0.35)
        }
        Canvas {
            id: icon
            anchors.centerIn: parent
            width: parent.height * 0.4
            height: width
            onWidthChanged: requestPaint()
            Connections {
                target: btn
                function onToneChanged() { icon.requestPaint(); }
            }
            onPaint: {
                const ctx = getContext("2d");
                ctx.reset();
                const w = width, h = height;
                ctx.fillStyle = "rgba(" + Math.round(btn.tone.r * 255) + "," + Math.round(btn.tone.g * 255) + ","
                                + Math.round(btn.tone.b * 255) + ",1)";
                ctx.beginPath();
                if (btn.forward) {
                    ctx.moveTo(w * 0.2, 0); ctx.lineTo(w * 0.85, h / 2); ctx.lineTo(w * 0.2, h);
                } else {
                    ctx.moveTo(w * 0.8, 0); ctx.lineTo(w * 0.15, h / 2); ctx.lineTo(w * 0.8, h);
                }
                ctx.closePath();
                ctx.fill();
            }
        }
        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: btn.clicked()
        }
    }

    // ================= panel view =================
    compactRepresentation: MouseArea {
        id: compact
        readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical

        Layout.minimumWidth: vertical ? 0 : compactLabel.implicitWidth + Kirigami.Units.smallSpacing * 2
        Layout.minimumHeight: vertical ? compactLabel.implicitHeight : 0
        onClicked: root.expanded = !root.expanded

        Text {
            anchors.centerIn: parent
            anchors.horizontalCenterOffset: -Math.max(1, compactLabel.font.pixelSize * 0.06)
            text: compactLabel.text
            font: compactLabel.font
            color: root.accent
            opacity: 0.8
        }
        Text {
            id: compactLabel
            anchors.centerIn: parent
            // vertical panels only have room for the day number
            text: compact.vertical ? root.pad(root.today.getDate(), 2)
                                   : root.pad(root.today.getDate(), 2) + " " + Qt.formatDate(root.today, "MMM").toUpperCase()
            color: root.primary
            font.family: root.fontFamily
            font.bold: true
            font.features: { "tnum": 1 }
            font.pixelSize: compact.vertical ? compact.width * 0.4 : compact.height * 0.55
        }
    }

    // ================= desktop / popup view =================
    fullRepresentation: Item {
        id: full

        // ---- size tiers ----
        //   tiny  - today only: big day number, weekday, month and week (no header)
        //   month - header, month line, the month grid and the date line
        // In grid units, so display scaling doesn't matter.
        readonly property real gu: Kirigami.Units.gridUnit
        readonly property string tier: (width < gu * 11 || height < gu * 10) ? "tiny" : "month"
        readonly property bool tiny: tier === "tiny"
        // remember the layout for the settings page (skipped before the widget has a size)
        function saveTier() {
            if (width > 0 && height > 0 && Plasmoid.configuration.layoutTier !== tier)
                Plasmoid.configuration.layoutTier = tier;
        }
        onWidthChanged: saveTier()
        onHeightChanged: saveTier()

        Layout.preferredWidth: gu * 18
        Layout.preferredHeight: gu * 19
        Layout.minimumWidth: gu * 6
        Layout.minimumHeight: gu * 3.5

        // Scale unit: everything is sized relative to this so the widget resizes cleanly.
        readonly property real u: Math.max(3, tiny ? Math.min(width / 13, height / 6.4)
                                                   : Math.min(width / 18, height / 19))
        // Text never shrinks below this, so HUD labels stay readable at small sizes.
        readonly property real minText: gu * (tiny ? 0.5 : 0.6)
        function textSize(k) { return Math.max(minText, u * k); }

        // Holo: dark backdrop that fades to transparent at the edges
        Item {
            id: fadeSource
            anchors.fill: frame
            visible: false
            Rectangle {
                anchors.fill: parent
                anchors.margins: full.u * 1.2
                radius: full.u
                color: Qt.rgba(0.02, 0.02, 0.07, root.backgroundAlpha)
            }
        }
        MultiEffect {
            anchors.fill: fadeSource
            source: fadeSource
            visible: root.holo && root.backgroundAlpha > 0
            autoPaddingEnabled: true
            blurEnabled: true
            blurMax: 64
            blur: 1.0
        }

        // Chamfered HUD frame (outline in Panel style, corner brackets in Holo style)
        Item {
            id: frame
            anchors.fill: parent
            anchors.margins: Math.round(full.u * 0.4)
            readonly property real c: full.u * 1.6
        }

        Shape {
            anchors.fill: frame
            visible: !root.holo
            layer.enabled: true
            layer.samples: 4

            ShapePath {
                strokeColor: root.borderEnabled ? root.withAlpha(root.primary, 0.6) : "transparent"
                strokeWidth: Math.max(1, full.u * 0.08)
                fillColor: Qt.rgba(0.02, 0.02, 0.07, root.backgroundAlpha)
                joinStyle: ShapePath.MiterJoin
                startX: frame.c; startY: 0
                PathLine { x: frame.width;           y: 0 }
                PathLine { x: frame.width;           y: frame.height - frame.c }
                PathLine { x: frame.width - frame.c; y: frame.height }
                PathLine { x: 0;                     y: frame.height }
                PathLine { x: 0;                     y: frame.c }
                PathLine { x: frame.c;               y: 0 }
            }
        }

        // Holo corner brackets: same chamfered silhouette, only the corners drawn
        Shape {
            id: brackets
            anchors.fill: frame
            visible: root.holo && root.borderEnabled
            layer.enabled: true
            layer.samples: 4
            readonly property real w: frame.width
            readonly property real h: frame.height
            readonly property real c: frame.c
            readonly property real arm: full.u * 1.8

            ShapePath {
                strokeColor: root.withAlpha(root.primary, 0.8)
                strokeWidth: Math.max(1, full.u * 0.12)
                fillColor: "transparent"
                joinStyle: ShapePath.MiterJoin
                capStyle: ShapePath.FlatCap

                startX: 0; startY: brackets.c + brackets.arm
                PathLine { x: 0;                         y: brackets.c }
                PathLine { x: brackets.c;                y: 0 }
                PathLine { x: brackets.c + brackets.arm; y: 0 }
                PathMove { x: brackets.w - brackets.arm; y: 0 }
                PathLine { x: brackets.w;                y: 0 }
                PathLine { x: brackets.w;                y: brackets.arm }
                PathMove { x: brackets.w;                y: brackets.h - brackets.c - brackets.arm }
                PathLine { x: brackets.w;                y: brackets.h - brackets.c }
                PathLine { x: brackets.w - brackets.c;   y: brackets.h }
                PathLine { x: brackets.w - brackets.c - brackets.arm; y: brackets.h }
                PathMove { x: brackets.arm;              y: brackets.h }
                PathLine { x: 0;                         y: brackets.h }
                PathLine { x: 0;                         y: brackets.h - brackets.arm }
            }
        }

        Rectangle {
            visible: root.borderEnabled
            x: frame.x + frame.width - width - full.u * 2
            y: frame.y - height / 2
            width: full.u * 5
            height: full.u * 0.3
            color: root.accent
        }
        Rectangle {
            visible: root.borderEnabled
            x: frame.x + full.u * 2
            y: frame.y + frame.height - height / 2
            width: full.u * 3
            height: full.u * 0.3
            color: root.primary
        }

        // Slow sweeping scan band, moved by a ~15 fps timer
        Timer {
            interval: 66
            repeat: true
            running: sweepArea.visible && root.fullShown
            onTriggered: {
                const travel = sweepArea.height + sweepBand.height;
                sweepBand.y += travel / (5000 / interval);
                if (sweepBand.y > sweepArea.height)
                    sweepBand.y = -sweepBand.height;
            }
        }
        Item {
            id: sweepArea
            anchors.fill: frame
            anchors.margins: frame.c * 0.5
            clip: true
            visible: root.sweepEnabled

            Rectangle {
                id: sweepBand
                width: parent.width
                height: parent.height * 0.3
                y: -height
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "transparent" }
                    GradientStop { position: 0.5; color: root.withAlpha(root.primary, 0.08) }
                    GradientStop { position: 1.0; color: "transparent" }
                }
            }
        }

        // Content. Rendered through one effect: neon glow, or (Holo without glow)
        // a soft dark shadow that keeps text readable on bright wallpapers.
        Item {
            id: contentLayer
            anchors.fill: frame
            anchors.margins: Math.round(full.u * (full.tiny ? 0.25 : 0.5))

            layer.enabled: root.glowEnabled || root.holo
            layer.effect: MultiEffect {
                blurMax: 24
                shadowEnabled: true
                shadowColor: root.glowEnabled ? root.primary : "black"
                shadowBlur: root.glowEnabled ? 0.45 : 0.8
                shadowOpacity: root.glowEnabled ? 0.75 : 0.6
                shadowHorizontalOffset: 0
                shadowVerticalOffset: 0
            }

            // Only the layout on screen is built (month grid or today card)
            Loader {
                anchors.fill: parent
                active: !full.tiny
                sourceComponent: Component {
                    ColumnLayout {
                        id: content
                        anchors.fill: parent
                        anchors.leftMargin: full.u * 0.7
                        anchors.rightMargin: full.u * 0.7
                        anchors.topMargin: full.u * 0.4
                        anchors.bottomMargin: full.u * 0.4
                        spacing: full.u * 0.4

                        // ---- header ----
                        RowLayout {
                            id: headerRow
                            visible: root.headerEnabled
                            Layout.fillWidth: true
                            spacing: full.u * 0.5

                            Rectangle {
                                Layout.preferredWidth: full.u * 0.45
                                Layout.preferredHeight: full.u * 0.45
                                color: root.accent
                                // dims while another month is shown (click the title to go back)
                                opacity: root.onTodayMonth ? 1 : 0.25
                            }
                            HudLabel {
                                id: headerTitle
                                font.family: root.fontFamily
                                text: "SYS.CALENDAR"
                                color: root.primary
                                font.pixelSize: full.textSize(0.85)
                                font.letterSpacing: full.u * 0.08
                                opacity: 0.8
                                Layout.fillWidth: true
                            }
                            HudLabel {
                                // hidden when there isn't room next to the title
                                visible: headerRow.width >= full.u * 0.45 + headerTitle.implicitWidth + implicitWidth + headerRow.spacing * 2
                                font.family: root.fontFamily
                                text: "WK" + root.pad(root.isoWeek(root.today), 2) + " // D" + root.pad(root.dayOfYear(root.today), 3)
                                font.pixelSize: full.textSize(0.85)
                                color: root.accent
                            }
                        }

                        // ---- divider ----
                        Item {
                            visible: root.headerEnabled
                            Layout.fillWidth: true
                            Layout.preferredHeight: Math.max(2, full.u * 0.12)
                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width
                                height: 1
                                color: root.withAlpha(root.primary, 0.4)
                            }
                            Rectangle {
                                width: full.u * 3
                                height: parent.height
                                color: root.accent
                            }
                        }

                        // ---- month and navigation ----
                        RowLayout {
                            visible: root.showMonthNav
                            Layout.fillWidth: true
                            spacing: full.u * 0.5

                            ArrowButton {
                                forward: false
                                tone: root.primary
                                Layout.preferredWidth: full.textSize(1.0) * 1.6
                                Layout.preferredHeight: full.textSize(1.0) * 1.6
                                onClicked: root.shiftMonth(-1)
                            }
                            Item {
                                Layout.fillWidth: true
                                Layout.preferredHeight: full.textSize(1.0) * 1.6

                                // accent ghost, offset while glitching
                                HudLabel {
                                    anchors.fill: parent
                                    visible: root.glitching
                                    text: titleLabel.text
                                    font: titleLabel.font
                                    fontSizeMode: titleLabel.fontSizeMode
                                    minimumPixelSize: titleLabel.minimumPixelSize
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    color: root.accent
                                    opacity: 0.7
                                    transform: Translate { x: -root.glitchX * full.u * 1.5 }
                                }
                                HudLabel {
                                    id: titleLabel
                                    anchors.fill: parent
                                    text: root.monthTitle
                                    font.family: root.fontFamily
                                    font.bold: true
                                    font.pixelSize: full.textSize(1.0)
                                    font.letterSpacing: full.u * 0.05
                                    elide: Text.ElideNone
                                    fontSizeMode: Text.HorizontalFit
                                    minimumPixelSize: full.minText * 0.8
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    color: titleMouse.containsMouse && !root.onTodayMonth ? root.accent : root.primary
                                    transform: Translate { x: root.glitchX * full.u * 0.5 }
                                }
                                // click the title to jump back to the current month
                                MouseArea {
                                    id: titleMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: root.onTodayMonth && !root.picked ? Qt.ArrowCursor : Qt.PointingHandCursor
                                    onClicked: root.goToday()
                                }
                            }
                            ArrowButton {
                                forward: true
                                tone: root.primary
                                Layout.preferredWidth: full.textSize(1.0) * 1.6
                                Layout.preferredHeight: full.textSize(1.0) * 1.6
                                onClicked: root.shiftMonth(1)
                            }
                        }

                        // ---- grid: weekday row + 6 weeks, optional week-number column ----
                        Item {
                            id: grid
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            opacity: root.glitching ? 0.85 : 1
                            transform: Translate { x: root.glitchX * full.u }

                            readonly property int cols: root.showWeekNumbers ? 8 : 7
                            readonly property int lead: root.showWeekNumbers ? 1 : 0
                            readonly property real cellW: width / cols
                            readonly property real cellH: height / 7
                            readonly property real cellText: Math.max(full.minText * 0.8, Math.min(cellH * 0.5, cellW * 0.42))

                            // scroll to change month (one step per wheel notch); off while the month line is hidden
                            property real wheelAcc: 0
                            WheelHandler {
                                enabled: root.showMonthNav
                                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                                onWheel: event => {
                                    grid.wheelAcc += event.angleDelta.y;
                                    while (grid.wheelAcc >= 120) { grid.wheelAcc -= 120; root.shiftMonth(-1); }
                                    while (grid.wheelAcc <= -120) { grid.wheelAcc += 120; root.shiftMonth(1); }
                                }
                            }

                            // weekday names
                            Repeater {
                                model: 7
                                HudLabel {
                                    required property int index
                                    readonly property int dow: (root.firstDay + index) % 7
                                    x: (grid.lead + index) * grid.cellW
                                    width: grid.cellW
                                    height: grid.cellH
                                    text: Qt.locale().dayName(dow, Locale.ShortFormat).toUpperCase()
                                    font.family: root.fontFamily
                                    font.pixelSize: grid.cellText * 0.8
                                    font.bold: true
                                    elide: Text.ElideNone
                                    fontSizeMode: Text.HorizontalFit
                                    minimumPixelSize: full.minText * 0.6
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    color: root.highlightWeekends && root.workDays.indexOf(dow) < 0 ? root.accent : root.primary
                                    opacity: 0.7
                                }
                            }
                            // line under the weekday names
                            Rectangle {
                                x: grid.lead * grid.cellW
                                y: grid.cellH - height
                                width: grid.cellW * 7
                                height: 1
                                color: root.withAlpha(root.primary, 0.3)
                            }

                            // ISO week numbers
                            Repeater {
                                model: root.showWeekNumbers ? 6 : 0
                                HudLabel {
                                    required property int index
                                    // the week that holds most of the row (its Thursday, for Monday starts)
                                    readonly property date mid: root.dayAt(index * 7 + 3)
                                    y: (index + 1) * grid.cellH
                                    width: grid.cellW
                                    height: grid.cellH
                                    text: root.pad(root.isoWeek(mid), 2)
                                    font.family: root.fontFamily
                                    font.pixelSize: grid.cellText * 0.7
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    color: root.accent
                                    opacity: root.showOtherMonths || mid.getMonth() === root.viewMonth ? 0.55 : 0
                                }
                            }
                            Rectangle {
                                visible: root.showWeekNumbers
                                x: grid.cellW - width
                                y: grid.cellH
                                width: 1
                                height: grid.cellH * 6
                                color: root.withAlpha(root.primary, 0.2)
                            }

                            // days
                            Repeater {
                                model: 42
                                Item {
                                    id: cell
                                    required property int index
                                    readonly property date day: root.dayAt(index)
                                    readonly property bool inMonth: day.getMonth() === root.viewMonth
                                    readonly property bool isToday: root.sameDay(day, root.today)
                                    readonly property bool isPicked: root.picked !== null && root.sameDay(day, root.picked)
                                    readonly property bool weekend: root.highlightWeekends && root.isWeekend(day)

                                    x: (grid.lead + index % 7) * grid.cellW
                                    y: (Math.floor(index / 7) + 1) * grid.cellH
                                    width: grid.cellW
                                    height: grid.cellH
                                    visible: inMonth || root.showOtherMonths

                                    Rectangle {
                                        anchors.fill: parent
                                        anchors.margins: Math.max(1, full.u * 0.1)
                                        color: cell.isToday ? root.withAlpha(root.primary, cell.inMonth ? 0.9 : 0.4)
                                             : dayMouse.containsMouse ? root.withAlpha(root.primary, 0.15) : "transparent"
                                        border.width: cell.isPicked || dayMouse.containsMouse ? Math.max(1, full.u * 0.08) : 0
                                        border.color: cell.isPicked ? root.accent : root.withAlpha(root.primary, 0.6)
                                    }
                                    // accent tick on today
                                    Rectangle {
                                        visible: cell.isToday
                                        anchors.right: parent.right
                                        anchors.top: parent.top
                                        anchors.margins: Math.max(1, full.u * 0.1)
                                        width: parent.width * 0.3
                                        height: Math.max(2, full.u * 0.15)
                                        color: root.accent
                                    }
                                    HudLabel {
                                        anchors.fill: parent
                                        text: cell.day.getDate()
                                        font.family: root.fontFamily
                                        font.pixelSize: grid.cellText
                                        font.bold: cell.isToday || cell.isPicked
                                        elide: Text.ElideNone
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                        color: cell.isToday ? root.ink : cell.weekend ? root.accent : root.primary
                                        opacity: cell.inMonth || cell.isToday ? 1 : 0.3
                                    }
                                    MouseArea {
                                        id: dayMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: root.pick(cell.day)
                                    }
                                }
                            }
                        }

                        // ---- footer: picked day (or today) and its distance from today ----
                        RowLayout {
                            id: footer
                            visible: root.showFooter
                            Layout.fillWidth: true
                            spacing: full.u * 0.8

                            HudLabel {
                                id: footerDate
                                text: root.dateLine(root.focusDay)
                                font.family: root.fontFamily
                                font.pixelSize: full.textSize(0.8)
                                font.bold: true
                                color: root.primary
                                Layout.fillWidth: true
                                elide: Text.ElideNone
                                fontSizeMode: Text.HorizontalFit
                                minimumPixelSize: full.minText * 0.8
                            }
                            HudLabel {
                                visible: footer.width >= footerDate.implicitWidth + implicitWidth + footer.spacing
                                text: root.relativeText(root.focusDay)
                                font.family: root.fontFamily
                                font.pixelSize: full.textSize(0.75)
                                color: root.accent
                                opacity: 0.9
                            }
                        }
                    }
                }
            }

            // ---- tiny: today only. Side by side when wide, stacked when narrow ----
            Loader {
                anchors.fill: parent
                active: full.tiny
                sourceComponent: Component {
                    GridLayout {
                        id: dayCard
                        anchors.fill: parent
                        anchors.leftMargin: full.u * 0.9
                        anchors.rightMargin: full.u * 0.9
                        anchors.topMargin: full.u * 0.5
                        anchors.bottomMargin: full.u * 0.5
                        readonly property bool side: width / Math.max(1, height) >= 1.6
                        // width left for the text lines; a line that can't fit at a readable size is hidden
                        readonly property real lineRoom: side ? width - height * 1.25 - columnSpacing : width
                        readonly property bool linesShown: weekdayMetrics.advanceWidth <= lineRoom
                        readonly property var lines: [
                            { text: Qt.locale().standaloneDayName(root.today.getDay(), Locale.LongFormat).toUpperCase(), accent: false, bold: true },
                            { text: Qt.locale().standaloneMonthName(root.today.getMonth(), Locale.ShortFormat).toUpperCase()
                                    + " // " + root.today.getFullYear(), accent: false, bold: false },
                            { text: "WK" + root.pad(root.isoWeek(root.today), 2) + " // D" + root.pad(root.dayOfYear(root.today), 3),
                              accent: true, bold: false }
                        ]
                        TextMetrics {
                            id: weekdayMetrics
                            font.family: root.fontFamily
                            font.bold: true
                            font.pixelSize: full.minText
                            text: dayCard.lines[0].text
                        }
                        columns: side && linesShown ? 2 : 1
                        columnSpacing: full.u * 0.8
                        rowSpacing: 0

                        Item {
                            Layout.fillHeight: true
                            Layout.fillWidth: !dayCard.side || !dayCard.linesShown
                            Layout.preferredWidth: dayCard.side && dayCard.linesShown ? dayCard.height * 1.25 : -1
                            Layout.preferredHeight: dayCard.side || !dayCard.linesShown ? -1 : dayCard.height * 0.55

                            HudLabel {
                                anchors.fill: parent
                                anchors.leftMargin: -Math.max(1, dayNumber.contentHeight * 0.05)
                                text: dayNumber.text
                                font: dayNumber.font
                                fontSizeMode: Text.Fit
                                minimumPixelSize: dayNumber.minimumPixelSize
                                horizontalAlignment: dayNumber.horizontalAlignment
                                verticalAlignment: Text.AlignVCenter
                                elide: Text.ElideNone
                                color: root.accent
                                opacity: 0.8
                            }
                            HudLabel {
                                id: dayNumber
                                anchors.fill: parent
                                text: root.pad(root.today.getDate(), 2)
                                font.family: root.fontFamily
                                font.bold: true
                                font.pixelSize: 400
                                fontSizeMode: Text.Fit
                                minimumPixelSize: 6
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                elide: Text.ElideNone
                                color: root.primary
                            }
                        }

                        ColumnLayout {
                            visible: dayCard.linesShown
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            spacing: 0

                            Repeater {
                                model: dayCard.lines
                                HudLabel {
                                    required property var modelData
                                    visible: lineMetrics.advanceWidth <= dayCard.lineRoom
                                    TextMetrics {
                                        id: lineMetrics
                                        font.family: root.fontFamily
                                        font.bold: modelData.bold
                                        font.pixelSize: full.minText
                                        text: modelData.text
                                    }
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                    text: modelData.text
                                    font.family: root.fontFamily
                                    font.bold: modelData.bold
                                    font.pixelSize: full.u * 1.3
                                    font.letterSpacing: full.u * 0.05
                                    fontSizeMode: Text.Fit
                                    minimumPixelSize: full.minText
                                    elide: Text.ElideNone
                                    horizontalAlignment: dayCard.side ? Text.AlignLeft : Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    color: modelData.accent ? root.accent : root.primary
                                    opacity: modelData.accent ? 0.9 : 1
                                }
                            }
                        }
                    }
                }
            }
        }

        Canvas {
            anchors.fill: frame
            anchors.margins: frame.c * 0.5
            visible: root.scanlinesEnabled
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                ctx.fillStyle = "rgba(0, 0, 0, 0.18)";
                for (let y = 0; y < height; y += 3)
                    ctx.fillRect(0, y, width, 1);
            }
        }
    }
}
