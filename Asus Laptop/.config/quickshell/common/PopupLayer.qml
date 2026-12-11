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
    // (500 ms: fast, a little past the end and back, Theme "motion"). Back
    // in: the content zips up and the panel follows it (closing, below);
    // a side panel, or a popup without rows, goes back fast from the start
    // (effects curve, 170 ms). Started by hand (not a Behavior), so it also runs right
    // after the popup is created.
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
        duration: 170
        // fast at the start, like the opening (the exit curve starts slowly,
        // which felt slow here)
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.curveEffects
    }
    // a side panel goes in once its rows have folded away
    Timer {
        id: slideInWait
        onTriggered: slideIn.start()
    }
    function slideTo(value) {
        const opening = value > progress;
        slideOut.stop();
        slideIn.stop();
        slideInWait.stop();
        leave.stop();
        if (opening) {
            slideOut.from = progress;
            slideOut.to = value;
            slideOut.start();
            startCascade();
        } else {
            slideIn.from = progress;
            slideIn.to = value;
            closeContent();
        }
    }

    // ── the content following the panel ──────────────────────────────────
    // Opening, the content's rows come with the panel, one after the other
    // (durStagger apart): each fades in (effects curve) and slides the last
    // bit out of the frame's edge (fast spatial curve). The rows are the
    // content's own items, or the items of its one layout. Closing, they
    // leave in reverse (below).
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
    // and the Scale it folds with when closing
    property var scaleObjects: []
    function shiftFor(row) {
        const i = shiftOwners.indexOf(row);
        if (i >= 0)
            return shiftObjects[i];
        // a row with transforms of its own only fades
        if (row.transform.length > 0)
            return null;
        const t = Qt.createQmlObject("import QtQuick\nTranslate {}", row);
        const sc = Qt.createQmlObject("import QtQuick\nScale {}", row);
        row.transform = [t, sc];
        shiftOwners.push(row);
        shiftObjects.push(t);
        scaleObjects.push(sc);
        return t;
    }
    function scaleFor(row) {
        const i = shiftOwners.indexOf(row);
        return i >= 0 ? scaleObjects[i] : null;
    }
    function startCascade() {
        contentFade.stop();
        leave.stop();
        holdContent = false;
        for (const sc of scaleObjects) {
            if (sc)
                sc.yScale = 1;
        }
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
    // ── closing: the content zips up ─────────────────────────────────────
    // The row farthest from the frame's edge goes first, then the next one
    // in, up to the edge (rows level with each other go together, 12 ms
    // apart, all within 75 ms): each folds to half its height toward the
    // edge (90 ms) and fades (65 ms). About as quick as the opening looks:
    // that one is 500 ms, but almost all of its movement is in the first
    // 75 ms (measured on a 120 fps video). The panel's edge travels from one
    // band of rows to the next as they start folding (edgePath), so the
    // panel shrinks right behind them, and goes the last bit in after the
    // last row (60 ms). Meanwhile the content stays where it is
    // (holdContent). Items that hold other rows (a card) don't fold: they
    // fade with their last row, and the panel's edge cuts them off on the
    // way. A side panel folds its rows the same way, bottom first, and then
    // goes in (slideIn). A popup without rows fades as a whole.
    // PopupLoader keeps a closing popup long enough (closeTime).
    readonly property int zipStep: 12
    readonly property int zipSpread: 75
    readonly property int zipFold: 90
    readonly property int zipFade: 65
    readonly property int zipTail: 60
    property bool holdContent: false
    property bool zipping: false
    property var leaveDelays: []
    property var leaveFrom: []
    property var leaveShiftFrom: []
    property var leaveNear: []
    property var leaveSize: []
    property var leaveHolder: []
    // where the panel's edge goes: [time (ms), distance from the frame's
    // edge], from the bottom of the farthest band of rows to the top of the
    // nearest one
    property var edgePath: []
    property var scales: []
    property real leaveFromProgress: 1
    property real leaveEndDepth: 0
    property real leaveTime: 0
    onLeaveTimeChanged: applyLeave()
    NumberAnimation {
        id: leave
        target: popupLayer
        property: "leaveTime"
        from: 0
    }
    function holds(a, b) {
        for (let p = b.parent; p; p = p.parent) {
            if (p === a)
                return true;
        }
        return false;
    }
    function closeContent() {
        cascade.stop();
        if (rows.length === 0) {
            contentFade.from = inner.opacity;
            contentFade.restart();
            slideIn.start();
            return;
        }
        const pos = rows.map(r => {
            if (!r)
                return { y: 0, h: 0 };
            const pt = r.mapToItem(inner, 0, 0);
            return { y: pt.y, h: r.height };
        });
        // how far each row's near side is from the frame's edge (side
        // panels: from the top, so the bottom row goes first)
        const near = pos.map(q => side === "top" ? q.y + padding : side === "bottom" ? inner.height - q.y - q.h + padding : q.y);
        const keys = near.map(n => Math.round(n / 4));
        const bands = [...new Set(keys)].sort((x, y) => y - x);
        const step = bands.length > 1 ? Math.min(zipStep, zipSpread / (bands.length - 1)) : 0;
        const delaysNow = keys.map(k => bands.indexOf(k) * step);
        // a row that holds other rows leaves with the last of them
        leaveHolder = rows.map((r, i) => rows.some((o, j) => j !== i && r && o && holds(r, o)));
        leaveDelays = delaysNow.map((d, i) => {
            if (!leaveHolder[i])
                return d;
            let last = d;
            rows.forEach((o, j) => {
                if (j !== i && o && holds(rows[i], o))
                    last = Math.max(last, delaysNow[j]);
            });
            return last;
        });
        leaveNear = near;
        leaveSize = pos.map(q => q.h);
        leaveFrom = rows.map(r => r ? r.opacity : 0);
        leaveShiftFrom = shifts.map(t => t ? (acrossLeftRight ? t.x : t.y) : 0);
        scales = rows.map(r => r ? scaleFor(r) : null);
        zipping = !acrossLeftRight;
        leaveFromProgress = progress;
        const foldEnd = Math.max(...leaveDelays) + zipFold;
        // each band of rows: when it starts folding, and its far side
        const path = [];
        let nearest = Infinity;
        bands.forEach((k, b) => {
            let far = -Infinity;
            rows.forEach((r, i) => {
                if (r && !leaveHolder[i] && keys[i] === k)
                    far = Math.max(far, near[i] + pos[i].h);
            });
            if (far > -Infinity)
                path.push([b * step, far]);
        });
        rows.forEach((r, i) => {
            if (r && !leaveHolder[i])
                nearest = Math.min(nearest, near[i]);
        });
        if (path.length > 0)
            path.push([foldEnd, nearest === Infinity ? 0 : nearest]);
        edgePath = path;
        leaveEndDepth = 0;
        if (zipping) {
            holdContent = true;
            leave.to = foldEnd + zipTail;
        } else {
            leave.to = foldEnd;
            slideInWait.interval = Math.max(...leaveDelays) + zipFade;
            slideInWait.start();
        }
        leave.duration = leave.to;
        leaveTime = 0;
        leave.start();
    }
    // the panel's edge at time t: from band to band along edgePath
    function edgeAt(t) {
        const path = edgePath;
        if (path.length === 0)
            return 0;
        if (t <= path[0][0])
            return path[0][1];
        for (let i = 1; i < path.length; i++) {
            if (t <= path[i][0]) {
                const span = path[i][0] - path[i - 1][0];
                const f = span > 0 ? (t - path[i - 1][0]) / span : 1;
                return path[i - 1][1] + (path[i][1] - path[i - 1][1]) * f;
            }
        }
        return path[path.length - 1][1];
    }
    function applyLeave() {
        for (let i = 0; i < rows.length; i++) {
            const row = rows[i];
            if (!row)
                continue;
            const t = leaveTime - leaveDelays[i];
            const e = Theme.ease(Theme.curveStandard, t / zipFold);
            row.opacity = leaveFrom[i] * (1 - Theme.ease(Theme.curveEffects, t / zipFade));
            const shift = shifts[i];
            if (shift) {
                const off = leaveShiftFrom[i] * (1 - e);
                shift.x = acrossLeftRight ? off : 0;
                shift.y = acrossLeftRight ? 0 : off;
            }
            if (leaveHolder[i])
                continue;
            const sc = scales[i];
            if (sc) {
                sc.origin.y = side === "bottom" ? row.height : 0;
                sc.yScale = 1 - 0.5 * e;
            }
        }
        if (!zipping)
            return;
        const foldEnd = leave.to - zipTail;
        let depth;
        if (leaveTime <= foldEnd) {
            depth = Math.min(edgeAt(leaveTime) + padding, leaveFromProgress * body.depth);
            leaveEndDepth = depth;
        } else {
            depth = leaveEndDepth * (1 - Theme.ease(Theme.curveStandard, (leaveTime - foldEnd) / zipTail));
        }
        progress = body.depth > 0 ? Math.max(0, depth / body.depth) : 0;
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

        // the panel at its full size, its far edge at the edge of what's
        // shown; closing, the content stays where it is instead (holdContent)
        Item {
            x: (popupLayer.side === "left" ? shown.width - body.width : 0)
            y: popupLayer.holdContent ? (popupLayer.side === "bottom" ? shown.height - body.height : 0) : (popupLayer.side === "top" ? shown.height - body.height : 0)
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
