import QtQuick
import QtQuick.Effects

// Neon glow and Holo shadow for `source`. Declare it before the source so it draws underneath.
Item {
    id: glow

    required property Item source
    property bool glowEnabled: false
    property real strength: 0.7   // 0..1
    property bool holo: false
    property real unit: 10        // widget scale unit, so the glow grows with the widget

    visible: source.visible && (glowEnabled || holo)

    // Holo: soft dark shadow for contrast on bright wallpapers
    MultiEffect {
        anchors.fill: parent
        source: glow.source
        visible: glow.holo
        autoPaddingEnabled: true
        blurEnabled: true
        blurMax: 48
        blur: Math.min(1, glow.unit * 1.2 / 48)
        brightness: -1.0
        opacity: 0.6
    }
    // Wide outer halo, in each element's own color
    MultiEffect {
        anchors.fill: parent
        source: glow.source
        visible: glow.glowEnabled
        autoPaddingEnabled: true
        blurEnabled: true
        blurMax: 64
        blur: Math.min(1, glow.unit * 1.5 / 64)
        saturation: 0.3
        brightness: 0.3 * glow.strength
        opacity: glow.strength
    }
    // Tight inner glow
    MultiEffect {
        anchors.fill: parent
        source: glow.source
        visible: glow.glowEnabled
        autoPaddingEnabled: true
        blurEnabled: true
        blurMax: 32
        blur: Math.min(1, glow.unit * 0.3 / 32)
        opacity: 0.5 * glow.strength
    }
}
