import QtQuick
import QtQuick.Shapes
import Quickshell
import org.kde.kirigami as Kirigami
import "lib.js" as Lib

// The open island
Item {
    id: root
    required property var isle
    readonly property var names: ({ music: "Now playing", controls: "Controls", shelf: "Shelf", focus: "Focus", system: "System" })
    component Tool: Press { property string icon; property bool on: false; width: 28; height: 28; Sign { anchors.centerIn: parent; size: 15; source: parent.icon; color: parent.on ? Now.glow : Now.ink } }

    Word { x: 24; y: 14; text: root.names[root.isle.page]; color: Now.dim; font.weight: Font.DemiBold }
    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 13; spacing: 8
        Dial { visible: !!Now.battery; width: 16; height: 16; anchors.verticalCenter: parent.verticalCenter; value: Now.charge; ink: Now.low ? Now.warning : Now.good }
        Word { text: Qt.locale().toString(Now.date, "ddd d MMM") + "  ·  " + Now.oclock; font { pixelSize: 14; weight: Font.DemiBold } }
    }
    Row {
        anchors { right: parent.right; rightMargin: 16 }
        y: 8
        Tool { icon: "window-pin-symbolic"; on: root.isle.pinned; name: "Keep it open"; onClicked: root.isle.pinned = !root.isle.pinned }
        Tool { icon: "configure-symbolic"; name: "Settings"; onClicked: { root.isle.close(); Now.settings(""); } }
    }
    Loader {
        x: 24; y: 46; width: parent.width - 48; height: 136
        sourceComponent: ({ music: music, controls: controls, shelf: shelf, focus: focus, system: system })[root.isle.page]
    }
    Row {
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 3 }
        Repeater {
            model: root.isle.pages
            Press {
                required property string modelData
                readonly property bool on: root.isle.page === modelData
                plain: true
                name: root.names[modelData]
                width: on ? 32 : 24; height: 24
                onClicked: root.isle.page = modelData
                Rectangle { anchors.centerIn: parent; width: parent.on ? 18 : 6; height: 6; radius: 3; color: parent.on ? Now.glow : Now.ink; opacity: parent.on ? 1 : parent.hovered ? 0.8 : 0.4 }
            }
        }
    }

    Component { id: music; Item {
        Item {
            visible: !Now.song
            anchors.fill: parent
            Mascot { anchors.horizontalCenter: parent.horizontalCenter; y: 24; size: 40 }
            Word { anchors.horizontalCenter: parent.horizontalCenter; y: 82; text: "Nothing is playing"; font.pixelSize: 15 }
        }
        Item {
            visible: Now.song
            anchors.fill: parent
            readonly property var p: Now.player
            Cover { id: art; width: 116; radius: 18; y: 6 }
            Word { x: 134; y: 8; width: parent.width - x; text: parent.p?.trackTitle ?? ""; font { pixelSize: 19; weight: Font.DemiBold } }
            Word { x: 134; y: 33; width: parent.width - x; text: parent.p?.trackArtist ?? ""; font.pixelSize: 14; color: Now.dim }
            Item {
                id: seek
                x: 134; y: 56; width: parent.width - x; height: 28
                property real at: 0
                readonly property real length: parent.p?.lengthSupported ? parent.p.length : 0
                function look() { at = parent.p?.position ?? 0; }
                visible: length > 0
                Timer { running: seek.visible && Now.playing; repeat: true; interval: 1000; triggeredOnStart: true; onTriggered: if (!drag.pressed) seek.look() }
                Connections { target: Now.player; function onPositionChanged() { if (!drag.pressed) seek.look(); } }
                Component.onCompleted: look()
                Rectangle { y: 5; width: parent.width; height: 5; radius: 2.5; color: Now.well
                    Rectangle { height: 5; radius: 2.5; color: Now.ink; width: Math.max(5, parent.width * Math.min(1, seek.at / Math.max(1, seek.length))) } }
                Word { y: 14; text: Lib.clock(seek.at); font { pixelSize: 12; features: { "tnum": 1 } } color: Now.dim }
                Word { y: 14; anchors.right: parent.right; text: Lib.clock(seek.length); font { pixelSize: 12; features: { "tnum": 1 } } color: Now.dim }
                MouseArea { id: drag; anchors.fill: parent; enabled: Now.player?.canSeek ?? false; preventStealing: true
                    function aim(x) { seek.at = Math.max(0, Math.min(1, x / width)) * seek.length; }
                    onPressed: mouse => aim(mouse.x); onPositionChanged: mouse => aim(mouse.x); onReleased: Now.player.position = seek.at }
            }
            Row {
                x: 134 + (parent.width - 134 - width) / 2; y: 88; spacing: 18
                Press { name: "Previous"; width: 38; height: 38; enabled: Now.player?.canGoPrevious ?? false; onClicked: Now.player.previous(); Sign { anchors.centerIn: parent; size: 20; source: "media-skip-backward-symbolic" } }
                Press { name: Now.playing ? "Pause" : "Play"; plain: true; width: 38; height: 38; enabled: Now.player?.canTogglePlaying ?? false; onClicked: Now.player.togglePlaying()
                    Rectangle { anchors.fill: parent; radius: 19; color: Now.ink }
                    Sign { anchors.centerIn: parent; size: 18; color: Now.under; source: Now.playing ? "media-playback-pause-symbolic" : "media-playback-start-symbolic" } }
                Press { name: "Next"; width: 38; height: 38; enabled: Now.player?.canGoNext ?? false; onClicked: Now.player.next(); Sign { anchors.centerIn: parent; size: 20; source: "media-skip-forward-symbolic" } }
            }
        }
    } }

    Component { id: controls; Column {
        spacing: 8
        Row {
            id: levels
            spacing: 8
            readonly property bool dims: Now.cfg.brightness && Now.bright01 >= 0
            readonly property bool sounds: Now.cfg.volume && !!Now.sound
            readonly property real each: dims && sounds ? 222 : 452
            Level { visible: levels.dims; width: levels.each; name: "Brightness"; icon: "brightness-high-symbolic"; value: Math.max(0, Now.bright01); onMoved: to => Now.setBright(to) }
            Level { visible: levels.sounds; width: levels.each; name: "Volume"; icon: Now.soundIcon; value: Now.loud; onMoved: to => Now.setLoud(to) }
        }
        Row {
            visible: Now.cfg.actions
            component Act: Press { property string icon; width: 452 / 5; height: 54
                Sign { anchors.horizontalCenter: parent.horizontalCenter; y: 7; size: 18; source: parent.icon }
                Word { anchors.horizontalCenter: parent.horizontalCenter; y: 32; text: parent.name; font.pixelSize: 12 } }
            function go(command) { root.isle.close(); Now.run(command); }
            Act { name: Now.frozen ? "Move" : "Freeze"; icon: Now.frozen ? "media-playback-start-symbolic" : "media-playback-pause-symbolic"; onClicked: Now.freeze() }
            Act { name: "Next picture"; icon: "media-skip-forward-symbolic"; onClicked: Now.run(["litewallpaper-runtime", "--next"]) }
            Act { name: "Lock"; icon: "lock-symbolic"; onClicked: parent.go(["loginctl", "lock-session"]) }
            // Both freeze the screen, so the island closes first
            Act { name: "Screenshot"; icon: "camera-photo-symbolic"; onClicked: parent.go(["sh", "-c", "sleep 0.4; s=$HOME/.config/quickshell/snapshot/snapshot; [ -x $s ] && exec $s; exec spectacle -r"]) }
            Act { name: "Wallpaper"; icon: "image-x-generic-symbolic"; onClicked: parent.go(["litewallpaper"]) }
        }
        Row {
            visible: Now.switches
            spacing: 8
            Repeater { model: [["auto", "Auto"], ["day", "Day"], ["night", "Night"]]
                Press { required property var modelData; readonly property bool on: Now.when === modelData[0]; name: modelData[1]; width: 436 / 3; height: 32; onClicked: Now.turn(modelData[0])
                    Accessible.role: Accessible.RadioButton; Accessible.checked: on
                    Rectangle { anchors.fill: parent; radius: 16; color: !parent.on ? Now.well : Now.moss ? Now.grass.picked : Now.ink }
                    Word { anchors.centerIn: parent; text: parent.name; color: parent.on && !Now.moss ? Now.under : Now.ink; font.weight: Font.DemiBold } } }
        }
    } }

    Component { id: shelf; Item {
        Rectangle { anchors { fill: parent; bottomMargin: 6 } radius: 18; color: Now.well; border { width: 1; color: Qt.alpha(Now.ink, 0.2) } }
        Column {
            visible: !Now.cfg.files.length
            anchors.centerIn: parent
            spacing: 6
            Sign { anchors.horizontalCenter: parent.horizontalCenter; size: 26; source: "folder-download-symbolic" }
            Word { text: "Drop files here to keep them at hand"; font.pixelSize: 14 }
        }
        ListView {
            id: list
            anchors { fill: parent; margins: 8; bottomMargin: 34 }
            orientation: ListView.Horizontal
            interactive: contentWidth > width      // Else it takes every drag for itself
            clip: true
            model: Now.cfg.files
            delegate: Item {
                id: file
                required property string modelData
                readonly property string name: decodeURIComponent(modelData.replace(/\/$/, "").split("/").pop())
                readonly property bool picture: /\.(png|jpe?g|webp|gif|bmp|svg)$/i.test(name)
                width: 84; height: list.height
                Press {
                    anchors.fill: parent
                    name: file.name
                    onClicked: { Now.run(["xdg-open", file.modelData]); root.isle.close(); }
                    Image { id: thumb; visible: file.picture; anchors.horizontalCenter: parent.horizontalCenter; y: 6; width: 60; height: 50; asynchronous: true; fillMode: Image.PreserveAspectFit; sourceSize: Qt.size(120, 100); source: file.picture ? file.modelData : "" }
                    Kirigami.Icon { visible: !file.picture; anchors.horizontalCenter: parent.horizontalCenter; y: 6; width: 48; height: 48; source: /\/$/.test(file.modelData) || !/\./.test(file.name) ? "folder" : /\.pdf$/i.test(file.name) ? "application-pdf" : /\.(mp4|mkv|webm)$/i.test(file.name) ? "video-x-generic" : /\.(zip|gz|xz|7z)$/i.test(file.name) ? "package-x-generic" : "text-x-generic" }
                    Word { x: 4; y: 62; width: parent.width - 8; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideMiddle; text: file.name; font.pixelSize: 12 }
                }
                DragHandler { id: pull; target: null; dragThreshold: 6; grabPermissions: PointerHandler.CanTakeOverFromAnything }
                Drag.active: pull.active
                Drag.dragType: Drag.Automatic
                Drag.supportedActions: Qt.CopyAction
                Drag.mimeData: ({ "text/uri-list": file.modelData + "\r\n" })
                Press { name: "Take off the shelf"; anchors.right: parent.right; width: 26; height: 26; onClicked: Now.unpin(file.modelData); Sign { anchors.centerIn: parent; size: 12; source: "window-close-symbolic" } }
            }
        }
        Word { visible: Now.cfg.files.length > 0; x: 16; anchors { bottom: parent.bottom; bottomMargin: 14 } text: Now.cfg.files.length === 1 ? "1 file" : Now.cfg.files.length + " files"; font.pixelSize: 12; color: Now.dim }
        Press { visible: Now.cfg.files.length > 0; name: "Empty the shelf"; anchors { right: parent.right; rightMargin: 8; bottom: parent.bottom; bottomMargin: 9 } width: 112; height: 25; onClicked: Now.cfg.files = []; Word { anchors.centerIn: parent; text: parent.name; font.pixelSize: 12 } }
    } }

    Component { id: focus; Item {
        readonly property var goals: Now.cfg.goals.map((g, i) => [g, i]).filter(g => g[0])
        Dial { id: dial; y: 6; width: 116; height: 116; line: 8; value: Now.timing && Now.length ? Now.left / Now.length : 0
            Word { anchors.centerIn: parent; text: Now.timing || Now.over ? Lib.clock(Now.left) : "Focus"; font { pixelSize: 23; weight: Font.DemiBold; features: { "tnum": 1 } } } }
        Row {
            x: 140; y: 8; spacing: 8
            Repeater { model: Now.timing || Now.over ? [] : [5, 15, 25, 50]
                Press { required property int modelData; name: modelData + " min"; width: 72; height: 34; onClicked: Now.focus(modelData); Rectangle { anchors.fill: parent; radius: 17; color: Now.well } Word { anchors.centerIn: parent; text: parent.name; font.weight: Font.DemiBold } } }
            Repeater { model: Now.timing ? [Now.ends ? "Pause" : "Go on", "Stop"] : []
                Press { required property int index; required property string modelData; name: modelData; width: 112; height: 34; onClicked: index ? Now.stopFocus() : Now.hold(); Rectangle { anchors.fill: parent; radius: 17; color: parent.index ? Now.well : Now.ink } Word { anchors.centerIn: parent; text: parent.modelData; font.weight: Font.DemiBold; color: parent.index ? Now.ink : Now.under } } }
        }
        Item {
            visible: Now.over
            x: 140; y: 14; width: 312; height: 110
            Word { text: Now.ending[0]; font { pixelSize: 19; weight: Font.DemiBold } }
            Word { y: 26; text: Now.ending[1]; color: Now.glow; font { pixelSize: 19; weight: Font.DemiBold } }
            Row { x: -4; y: 62; spacing: 8
                Repeater { model: Now.resting ? ["Focus again", "Done"] : Now.night && Now.moss ? ["Good night"] : ["5 min break", "Again"]
                    Press { required property int index; required property string modelData; name: modelData; width: index ? 86 : 134; height: 36
                        onClicked: if (Now.resting) index ? Now.stopFocus() : Now.focus(Now.worked); else if (index) Now.focus(Now.worked); else if (Now.night && Now.moss) root.isle.close(); else Now.focus(5, true)
                        Rectangle { anchors.fill: parent; radius: 18; color: parent.index ? Now.well : Now.glow } Word { anchors.centerIn: parent; text: parent.modelData; color: parent.index ? Now.ink : Now.under; font { pixelSize: 14; weight: Font.DemiBold } } } } }
        }
        Press { visible: !parent.goals.length && !Now.over; x: 134; y: 54; width: 312; height: 50; name: "Write up to three goals, then tick them off here."; onClicked: { root.isle.close(); Now.settings("goals"); }
            Word { x: 8; width: 296; anchors.verticalCenter: parent.verticalCenter; wrapMode: Text.Wrap; text: parent.name; color: Now.dim; font.underline: parent.hovered } }
        Column {
            visible: !Now.over
            x: 140; y: 52
            Repeater { model: parent.parent.goals
                Press { required property var modelData; readonly property bool done: Now.reached.includes(modelData[1]); name: modelData[0]; width: 312; height: 26
                    onClicked: Now.reached = done ? Now.reached.filter(i => i !== modelData[1]) : Now.reached.concat([modelData[1]])
                    Rectangle { x: 6; anchors.verticalCenter: parent.verticalCenter; width: 16; height: 16; radius: 5; color: parent.done ? Now.glow : "transparent"; border { width: parent.done ? 0 : 1.5; color: Now.dim }
                        Sign { visible: parent.parent.done; anchors.centerIn: parent; size: 11; source: "checkmark-symbolic"; color: Now.under } }
                    Word { x: 32; width: parent.width - 40; anchors.verticalCenter: parent.verticalCenter; text: parent.name; font { pixelSize: 14; strikeout: parent.done } } } }
        }
    } }

    readonly property color normal: Now.moss ? Now.grass.leaf : Now.glow       // Rings that need no attention
    Component { id: system; Item {
        Component.onCompleted: Now.looking++
        Component.onDestruction: Now.looking--
        Row {
            y: 2; spacing: 20
            component One: Item { id: one; property string name; property real value; property string word; property color ink: root.normal; width: 98; height: 88
                Dial { anchors.horizontalCenter: parent.horizontalCenter; width: 66; height: 66; line: 6; value: one.value; ink: one.ink; Word { anchors.centerIn: parent; text: one.word; font { pixelSize: 16; weight: Font.DemiBold } } }
                Word { anchors.horizontalCenter: parent.horizontalCenter; y: 69; text: one.name } }
            One { name: "Processor"; value: Now.cpu; word: Math.round(Now.cpu * 100) + "%" }
            One { name: "Memory"; value: Now.ram; word: Math.round(Now.ram * 100) + "%" }
            One { visible: Now.heat > 0; name: Now.heat > 85 ? "Too hot" : "Heat"; value: Now.heat / 100; word: Now.heat + "°"; ink: Now.heat > 85 ? Now.warning : root.normal }
            One { visible: !!Now.battery; name: Now.charging ? "Charging" : Now.low ? "Low battery" : "Battery"; value: Now.charge; word: Math.round(Now.charge * 100) + "%"; ink: Now.low ? Now.warning : root.normal }
        }
        Row {
            anchors { bottom: parent.bottom; bottomMargin: 8 }
            height: 30; spacing: 3
            Repeater { model: 40; Rectangle { required property int index; readonly property real part: Now.past[index - 40 + Now.past.length] ?? 0; anchors.bottom: parent.bottom; width: 8.3; radius: 2; height: Math.max(3, 30 * part); color: root.normal; opacity: part ? 0.9 : 0.25 } }
        }
    } }
}
