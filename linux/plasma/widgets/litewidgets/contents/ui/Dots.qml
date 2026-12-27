import QtQuick

// A picture made of round dots, from strings of 0 and 1
Item {
    id: root
    property var rows: []
    property real step: 6
    property color ink: "white"
    implicitWidth: (rows[0]?.length ?? 0) * step
    implicitHeight: rows.length * step
    Repeater {
        model: { const on = []; root.rows.forEach((r, y) => { for (let x = 0; x < r.length; x++) if (r[x] === "1") on.push({ x, y }); }); return on; }
        Rectangle { required property var modelData; x: modelData.x * root.step; y: modelData.y * root.step; width: root.step * 0.92; height: width; radius: width / 2; color: root.ink; }
    }
}
