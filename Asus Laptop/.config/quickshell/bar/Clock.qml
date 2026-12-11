// Clock island: "Tue 10 Nov · 21:47:05" in the top bar; hours, minutes and
// seconds stacked with the day under them in a side bar. Click it for the
// calendar popup (popups/CalendarPopup.qml).

import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.common
import qs.services

Island {
    id: island

    required property var screen
    // side bars: what a full bar leaves out (Bar.qml), and how much shorter
    // the island gets without it
    property bool hideDay: false
    property bool hideSeconds: false
    readonly property real daySaving: vertical ? weekday.implicitHeight + monthday.implicitHeight : 0
    readonly property real secondsSaving: vertical ? seconds.implicitHeight : 0

    padding: vertical ? 12 : 14
    clickable: true
    onClicked: BarState.toggleCalendar(island.screen)

    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }

    // top bar: one line
    Row {
        visible: !island.vertical
        spacing: 8
        Layout.alignment: Qt.AlignCenter

        Label {
            text: Qt.formatDateTime(clock.date, "ddd dd MMM")
            color: Qt.alpha(Theme.fg, 0.6)
        }
        Label {
            text: "·"
            color: Qt.alpha(Theme.fg, 0.45)
        }
        Label {
            text: Qt.formatDateTime(clock.date, "HH:mm:ss")
            font.weight: Font.Bold
        }
    }

    // side bars: stacked. A full side bar leaves out the day, then the
    // seconds (Bar.qml).
    Column {
        visible: island.vertical
        Layout.alignment: Qt.AlignCenter

        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(clock.date, "HH")
            font.weight: Font.Bold
        }
        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(clock.date, "mm")
            font.weight: Font.Bold
        }
        Label {
            id: seconds
            visible: !island.hideSeconds
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(clock.date, "ss")
            font.weight: Font.Bold
        }
        Label {
            id: weekday
            visible: !island.hideDay
            anchors.horizontalCenter: parent.horizontalCenter
            topPadding: 2
            text: Qt.formatDateTime(clock.date, "ddd")
            color: Theme.dim
            font.pixelSize: 11
        }
        Label {
            id: monthday
            visible: !island.hideDay
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(clock.date, "dd")
            color: Theme.dim
        }
    }
}
