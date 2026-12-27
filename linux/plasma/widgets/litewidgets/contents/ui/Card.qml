import QtQuick
import QtQuick.Effects
import QtQuick.Window
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid

// The glass behind a widget
Item {
    id: card
    property bool bare: false       // Without glass, unless the widget's settings say otherwise
    readonly property bool shown: Plasmoid.configuration.card === "on" || !bare && Plasmoid.configuration.card !== "off"
    property color paper: "transparent"     // A colour of its own instead of the glass
    readonly property color fill: paper.a > 0 ? paper : Qt.alpha(Look.tint, Look.shade / 100)
    // With hardly anything behind them the letters get a soft halo, so they stay readable on a busy picture
    readonly property bool halo: paper.a === 0 && Look.shadow || !shown || !frost.active && fill.a < 0.4
    property bool twice: true       // A second halo over the first, for small letters on the brightest grass
    layer.enabled: halo
    layer.smooth: true
    layer.textureSize: Qt.size(width * 2, height * 2)
    layer.effect: Glow { layer { enabled: card.twice; smooth: true; textureSize: Qt.size(width * 2, height * 2); effect: Glow {} } }
    readonly property real corners: Math.min(Look.corners, height / 2)

    Loader {
        id: frost
        anchors.fill: parent
        readonly property string picture: Look.still(Screen.name)
        readonly property var filter: Look.filter(Screen.name)
        active: card.shown && card.paper.a === 0 && Look.blur > 0 && picture !== ""
        sourceComponent: Item {
            id: glass
            readonly property int rim: 48       // Blurred too, so the edges are not paler
            // Every x and y above this is read, so it follows when the widget is moved or resized
            readonly property rect at: { for (let p = card; p; p = p.parent) { p.x; p.y; p.scale; p.width; } const a = card.mapToItem(null, 0, 0), b = card.mapToItem(null, card.width, 0); return Qt.rect(a.x, a.y, Math.max(0.01, (b.x - a.x) / card.width), 0); }
            Item {
                id: piece
                width: card.width + glass.rim * 2
                height: card.height + glass.rim * 2
                clip: true
                visible: false
                layer.enabled: true
                Image {
                    x: glass.rim - glass.at.x / glass.at.width
                    y: glass.rim - glass.at.y / glass.at.width
                    width: (card.Window.window?.width ?? 0) / glass.at.width
                    height: (card.Window.window?.height ?? 0) / glass.at.width
                    source: frost.picture
                    sourceSize.width: 480
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
                Rectangle { anchors.fill: parent; color: "black"; opacity: Math.max(0, -frost.filter.contrast) }
            }
            MultiEffect {
                id: soft
                width: piece.width
                height: piece.height
                source: piece
                visible: false
                layer.enabled: true
                autoPaddingEnabled: false
                blurEnabled: true
                blur: Look.blur / 100
                blurMax: 64
                brightness: frost.filter.brightness
                saturation: 0.15 + frost.filter.saturation
            }
            ShaderEffectSource { id: cut; width: card.width; height: card.height; sourceItem: soft; sourceRect: Qt.rect(glass.rim, glass.rim, card.width, card.height); visible: false }
            Kirigami.ShadowedTexture { anchors.fill: parent; source: cut; radius: card.corners; color: "transparent" }
        }
    }
    Rectangle {
        anchors.fill: parent
        visible: card.shown
        radius: card.corners
        color: card.fill
        border { width: Look.edge ? 1 : 0; color: Qt.alpha(Look.ink, 0.18) }
    }
}
