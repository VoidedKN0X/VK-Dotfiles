// A popup that grows out of the frame (control center, calendar, power menu,
// launcher, ...). It isn't a window of its own: it's drawn in the frame's own
// window (bar/Bar.qml) of its screen, so it is the same piece of glass with
// exactly the same blur, and it opens by growing out of the frame's edge
// instead of sliding in, and closes by going back into it. While it's open
// the frame takes the clicks of the whole screen, so a click outside the
// panel (also on the button that opened it) or Escape closes it.
// targetScreen is where it should be open (null: closed). It stays on
// shownScreen while it closes; its loader (common/PopupLoader.qml) keeps it
// loaded until it's back in.
//   attach  the frame side it grows out of; the bar's side unless set
//           ("bottom" for the launcher, wallpaper picker and clipboard)
//   place   along that side: "start", "center" or "end" (top bar: left,
//           middle, right; side bars and the bottom: top, middle, bottom)
//   fullHeight  it fills that whole side (the control center)
// With typing set it takes the keyboard as soon as it opens.
// (The popups in the middle of the screen are common/FloatingPopup.qml.)

import QtQuick

Item {
    id: popupLayer

    required property var targetScreen
    // where it is: targetScreen, and the last one while it closes
    property var shownScreen: null
    readonly property bool open: !!targetScreen
    onTargetScreenChanged: if (targetScreen)
        shownScreen = targetScreen
    // the edge of shownScreen's bar: "top", "left" or "right"
    // (BarState.edgeFor; this file is in common/, which services/ imports)
    required property string edge
    // a name for it (logs, debugging)
    required property string name
    // the frame side it grows out of ("" = the bar's side)
    property string attach: ""
    // along that side: "start", "center" or "end"
    property string place: "end"
    // the whole side
    property bool fullHeight: false
    // across the side it grows out of (left/right), along it (top/bottom)
    property int panelWidth: 380
    property int padding: 16
    // takes the keyboard at once (a search field): typing goes here until it
    // closes. Otherwise it gets the keyboard once clicked.
    property bool typing: false
    default property alias content: inner.data
    // the whole panel at its full size (its content measures against it)
    readonly property alias panel: body

    // read by the frame: while open it takes every click on the screen (not
    // while it closes: then clicks reach what's under it again)
    readonly property bool blocksScreen: open

    signal closeRequested

    // in the frame's window of the target screen (bar/Bar.qml registers it)
    parent: FrameHosts.hostFor(shownScreen?.name ?? "")
    visible: parent !== null
    width: parent?.width ?? 0
    height: parent?.height ?? 0

    readonly property string side: attach !== "" ? attach : edge
    readonly property bool acrossLeftRight: side === "left" || side === "right"

    // the desktop inside the frame
    readonly property real holeLeft: Theme.frameSize(edge, "left")
    readonly property real holeTop: Theme.frameSize(edge, "top")
    readonly property real holeRight: width - Theme.frameSize(edge, "right")
    readonly property real holeBottom: height - Theme.frameSize(edge, "bottom")
    // where the frame's inner edge is on the side it grows out of
    readonly property real base: side === "top" ? holeTop : side === "bottom" ? holeBottom : side === "left" ? holeLeft : holeRight

    // ── growing out of the frame ─────────────────────────────────────────
    // 0 = hidden in the frame, 1 = all the way out. Out on the spatial curve
    // (500 ms: fast, a little past the end and back, Theme "motion"); back
    // in on the exit curve (220 ms: starting slowly and speeding up). Started
    // by hand (not a Behavior), so it also runs right after the popup is
    // created.
    property real progress: 0
    NumberAnimation {
        id: slideOut
        target: popupLayer
        property: "progress"
        duration: Theme.durSpatial
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.curveSpatial
    }
    NumberAnimation {
        id: slideIn
        target: popupLayer
        property: "progress"
        duration: Theme.durExit
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.curveExit
    }
    function slideTo(value) {
        const opening = value > progress;
        slideOut.stop();
        slideIn.stop();
        const anim = opening ? slideOut : slideIn;
        anim.from = progress;
        anim.to = value;
        anim.start();
        if (opening)
            startCascade();
        else
            fadeContent();
    }

    // ── the content following the panel ──────────────────────────────────
    // Opening, the content's rows come with the panel, one after the other
    // (durStagger apart): each fades in (effects curve) and slides the last
    // bit out of the frame's edge (fast spatial curve). The rows are the
    // content's own items, or the items of its one layout. Closing, the
    // whole content fades out quickly while the panel goes back in.
    readonly property int cascadeDelay: 30
    // at most this many rows get their own beat; the rest come with the last
    readonly property int cascadeSteps: 12
    // layouts inside the content whose own items come one by one too (a
    // grid's diagonally, 16 ms a step: the calendar's days, the control
    // center's toggles). The items on the way to one still come as rows.
    property list<Item> cascadeInto: []
    property var rows: []
    property var delays: []
    property var shifts: []
    // the Translate made for a row (kept, so opening again makes no new ones)
    property var shiftOwners: []
    property var shiftObjects: []
    property real cascadeTime: 0
    onCascadeTimeChanged: applyCascade()
    NumberAnimation {
        id: cascade
        target: popupLayer
        property: "cascadeTime"
        from: 0
    }
    NumberAnimation {
        id: contentFade
        target: inner
        property: "opacity"
        to: 0
        duration: 110
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.curveEffects
    }
    // which way a row comes from: out of the frame's edge
    readonly property real cascadeOffset: side === "top" ? -14 : side === "bottom" ? 14 : side === "left" ? -22 : 22
    function shownChildren(item) {
        return Array.from(item.children).filter(c => c.visible && (c.width > 0 || c.height > 0));
    }
    function holdsCascade(item) {
        for (const target of Array.from(cascadeInto)) {
            for (let p = target; p; p = p.parent) {
                if (p === item)
                    return true;
            }
        }
        return false;
    }
    // fills rows and delays (ms after opening starts)
    function collectRows() {
        let top = shownChildren(inner);
        if (top.length === 1) {
            const inside = shownChildren(top[0]);
            if (inside.length > 1)
                top = inside;
        }
        const found = [], when = [];
        let step = 0;
        const delayAt = s => cascadeDelay + Theme.durStagger * Math.min(s, cascadeSteps);
        const walk = list => {
            for (const item of list) {
                if (Array.from(cascadeInto).indexOf(item) >= 0) {
                    const kids = shownChildren(item);
                    const cols = item.columns ?? 0;
                    if (cols > 1) {
                        const base = delayAt(step);
                        kids.forEach((k, i) => {
                            found.push(k);
                            when.push(base + 16 * (Math.floor(i / cols) + i % cols));
                        });
                        step += 2;
                    } else {
                        walk(kids);
                    }
                    continue;
                }
                found.push(item);
                when.push(delayAt(step));
                step++;
                if (holdsCascade(item))
                    walk(shownChildren(item));
            }
        };
        walk(top);
        rows = found;
        delays = when;
    }
    function shiftFor(row) {
        const i = shiftOwners.indexOf(row);
        if (i >= 0)
            return shiftObjects[i];
        // a row with transforms of its own only fades
        if (row.transform.length > 0)
            return null;
        const t = Qt.createQmlObject("import QtQuick\nTranslate {}", row);
        row.transform = [t];
        shiftOwners.push(row);
        shiftObjects.push(t);
        return t;
    }
    function startCascade() {
        contentFade.stop();
        inner.opacity = 1;
        collectRows();
        shifts = rows.map(r => shiftFor(r));
        cascade.stop();
        cascade.to = Math.max(0, ...delays) + Theme.durFastSpatial;
        cascade.duration = cascade.to;
        cascadeTime = 0;
        applyCascade();
        cascade.start();
    }
    function applyCascade() {
        for (let i = 0; i < rows.length; i++) {
            const row = rows[i];
            if (!row)
                continue;
            const t = cascadeTime - delays[i];
            row.opacity = Theme.ease(Theme.curveEffects, t / Theme.durEffects);
            const shift = shifts[i];
            if (shift) {
                const off = (1 - Theme.ease(Theme.curveFastSpatial, t / Theme.durFastSpatial)) * cascadeOffset;
                shift.x = acrossLeftRight ? off : 0;
                shift.y = acrossLeftRight ? 0 : off;
            }
        }
    }
    // every row where it belongs, fully shown (closing: the content fades as
    // a whole instead)
    function fadeContent() {
        cascade.stop();
        cascadeTime = cascade.to ?? 0;
        for (let i = 0; i < rows.length; i++) {
            if (rows[i])
                rows[i].opacity = 1;
            if (shifts[i]) {
                shifts[i].x = 0;
                shifts[i].y = 0;
            }
        }
        rows = [];
        delays = [];
        shifts = [];
        contentFade.from = inner.opacity;
        contentFade.restart();
    }
    onOpenChanged: {
        // a new popup: the start gate opens it
        if (!started)
            return;
        slideTo(open ? 1 : 0);
        if (open)
            inner.forceActiveFocus();
    }

    // a click outside the panel
    MouseArea {
        anchors.fill: parent
        enabled: popupLayer.open
        acceptedButtons: Qt.AllButtons
        onClicked: popupLayer.closeRequested()
    }

    // the glass, joined to the frame, as far out as it has grown
    FramePanel {
        side: popupLayer.side
        base: popupLayer.base
        from: popupLayer.acrossLeftRight ? body.y : body.x
        to: popupLayer.acrossLeftRight ? body.y + body.height : body.x + body.width
        depth: Math.max(1, body.depth * popupLayer.progress)
        span: popupLayer.fullHeight
    }

    // what's out of the frame so far: the content slides out with the edge
    Item {
        id: shown
        clip: true
        readonly property real depth: body.depth * popupLayer.progress
        x: popupLayer.side === "right" ? popupLayer.base - depth : popupLayer.side === "left" ? popupLayer.base : body.x
        y: popupLayer.side === "bottom" ? popupLayer.base - depth : popupLayer.side === "top" ? popupLayer.base : body.y
        width: popupLayer.acrossLeftRight ? depth : body.width
        height: popupLayer.acrossLeftRight ? body.height : depth

        // clicks inside the panel stay inside
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
        }

        // the panel at its full size, its far edge at the edge of what's shown
        Item {
            x: (popupLayer.side === "left" ? shown.width - body.width : 0)
            y: (popupLayer.side === "top" ? shown.height - body.height : 0)
            width: body.width
            height: body.height

            FocusScope {
                id: inner
                anchors.fill: parent
                anchors.margins: popupLayer.padding
                focus: true
                implicitHeight: childrenRect.height
                Keys.onEscapePressed: popupLayer.closeRequested()
            }
        }
    }

    // the panel's place and full size (in the frame's window)
    Item {
        id: body

        // along the side: where it may go, and how long it is
        readonly property real lo: popupLayer.acrossLeftRight ? popupLayer.holeTop : popupLayer.holeLeft
        readonly property real hi: popupLayer.acrossLeftRight ? popupLayer.holeBottom : popupLayer.holeRight
        readonly property real contentLength: inner.implicitHeight + popupLayer.padding * 2
        readonly property real length: {
            if (popupLayer.fullHeight)
                return hi - lo;
            const wanted = popupLayer.acrossLeftRight ? contentLength : popupLayer.panelWidth;
            return Math.min(wanted, hi - lo - 2 * Theme.cornerClearance);
        }
        // into the desktop
        readonly property real depth: popupLayer.acrossLeftRight ? popupLayer.panelWidth : Math.min(contentLength, popupLayer.holeBottom - popupLayer.holeTop - Theme.cornerClearance)
        readonly property real along: {
            if (popupLayer.fullHeight)
                return lo;
            if (popupLayer.place === "start")
                return lo + Theme.cornerClearance;
            if (popupLayer.place === "center")
                return (lo + hi - length) / 2;
            return hi - Theme.cornerClearance - length;
        }

        width: popupLayer.acrossLeftRight ? depth : length
        height: popupLayer.acrossLeftRight ? length : depth
        x: popupLayer.side === "left" ? popupLayer.holeLeft : popupLayer.side === "right" ? popupLayer.holeRight - width : along
        y: popupLayer.side === "top" ? popupLayer.holeTop : popupLayer.side === "bottom" ? popupLayer.holeBottom - height : along
    }

    // A popup is made when it opens; making it takes a few frames, which
    // would eat the start of the animation (it looked like a jump). So a new
    // one waits until it has drawn two frames, hidden in the frame, before
    // it moves.
    property int startFrames: 0
    property bool started: false
    FrameAnimation {
        id: startGate
        onTriggered: {
            popupLayer.startFrames++;
            if (popupLayer.startFrames >= 2) {
                stop();
                startFallback.stop();
                popupLayer.started = true;
                popupLayer.slideTo(popupLayer.open ? 1 : 0);
            }
        }
    }

    // in case the frames never come (the window not drawing): open anyway
    Timer {
        id: startFallback
        interval: 120
        onTriggered: {
            if (!popupLayer.started) {
                startGate.stop();
                popupLayer.started = true;
                popupLayer.slideTo(popupLayer.open ? 1 : 0);
            }
        }
    }

    Component.onCompleted: {
        if (targetScreen)
            shownScreen = targetScreen;
        inner.opacity = 0;
        if (open) {
            startGate.start();
            startFallback.start();
        } else {
            started = true;
            slideTo(0);
        }
        inner.forceActiveFocus();
    }
}
