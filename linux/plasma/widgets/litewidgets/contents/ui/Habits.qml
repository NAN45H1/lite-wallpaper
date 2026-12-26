import QtQuick
import org.kde.plasma.clock
import org.kde.plasma.plasmoid
import "lib.js" as Lib

Card {
    id: card
    readonly property date today: clock.dateTime
    readonly property var week: Lib.week(today)
    readonly property var days: Lib.load(Plasmoid.configuration.habitDays, {})
    function flip(habit, day) {
        const all = Object.assign({}, days), l = all[habit] ?? [];
        all[habit] = l.includes(day) ? l.filter(d => d !== day) : l.concat([day]);
        Plasmoid.configuration.habitDays = JSON.stringify(all);
    }
    Clock { id: clock }
    Ink { x: 22; y: 18; text: "Habits"; font { pixelSize: 21; weight: Font.DemiBold } }
    Row {
        x: 162; y: 24
        Repeater { model: card.week; Ink { required property string modelData; width: 24; horizontalAlignment: Text.AlignHCenter; text: Qt.locale().dayName(Lib.date(modelData).getDay(), Locale.ShortFormat).charAt(0).toUpperCase(); font { pixelSize: 14; weight: Font.DemiBold } } }
    }
    Column {
        x: 22; y: 50
        Repeater {
            model: Plasmoid.configuration.habits
            Item {
                id: habit
                required property string modelData
                readonly property var kept: card.days[modelData] ?? []
                readonly property int row: Lib.streak(kept, card.today)
                width: card.width - 44; height: 40
                Ink { width: 134; anchors.verticalCenter: parent.verticalCenter; elide: Text.ElideRight; text: habit.modelData; font { pixelSize: 17; weight: Font.DemiBold } }
                Row {
                    x: 140; anchors.verticalCenter: parent.verticalCenter
                    Repeater {
                        model: card.week
                        // The whole 24 by 40 place can be clicked
                        Item {
                            id: day
                            required property string modelData
                            readonly property bool kept: habit.kept.includes(modelData)
                            width: 24; height: 40
                            Accessible.role: Accessible.CheckBox
                            Accessible.name: habit.modelData + ", " + modelData
                            Accessible.checked: kept
                            HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
                            TapHandler { onTapped: card.flip(habit.modelData, day.modelData) }
                            Rectangle { anchors.centerIn: parent; width: 16; height: 16; radius: 8; color: day.kept ? Look.accent : hover.hovered ? Qt.alpha(Look.ink, 0.3) : "transparent"; border { width: day.kept ? 0 : 2; color: Look.ink } }
                        }
                    }
                }
                Ink { anchors { right: parent.right; verticalCenter: parent.verticalCenter } text: habit.row; font { pixelSize: 18; weight: Font.DemiBold } }
            }
        }
    }
}
