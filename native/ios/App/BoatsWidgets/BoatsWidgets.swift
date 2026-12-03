// BOATS — Home Screen widgets and the Live Activity (Lock Screen + Dynamic Island). Round 2 designs (owner, Dec 2).
// Target membership: BoatsWidgets only.
//
// Widgets: "Current set" (small + medium) and "Workout" (large, log reps on the widget).
// Every widget shows the Rest timer. Buttons say "Log".
// Six looks are built in (all kept so an update can switch back): change BoatsStyle.current.
// Mockups: https://claude.ai/artifact/EXN446tfnATnhtHFVvbbTa

import WidgetKit
import SwiftUI
import AppIntents

// MARK: - Bundle

@main
struct BoatsWidgetBundle: WidgetBundle {
    var body: some Widget {
        CurrentSetWidget()
        WorkoutWidget()
        RestLiveActivity()
    }
}

// MARK: - Styles (owner picked Radar; the others stay for later)

enum BoatsStyle: String, CaseIterable {
    case classic, night, waves, boatLine, radar, compass

    /// The look used everywhere. Owner's pick (Dec 2): radar.
    static let current: BoatsStyle = .radar

    var top: Color {
        switch self {
        case .classic, .boatLine: return Color(hex: 0x0A0A09)
        case .night: return Color(hex: 0x1A2230)
        case .waves: return Color(hex: 0x0C2333)
        case .radar: return Color(hex: 0x0A1B14)
        case .compass: return Color(hex: 0x1F1B16)
        }
    }
    var bottom: Color {
        switch self {
        case .classic, .boatLine: return Color(hex: 0x0A0A09)
        case .night: return Color(hex: 0x0E1626)
        case .waves: return Color(hex: 0x08131C)
        case .radar: return Color(hex: 0x06110D)
        case .compass: return Color(hex: 0x141210)
        }
    }
    /// Timer number, progress line, Dynamic Island glyphs.
    var accent: Color {
        switch self {
        case .radar: return Color(hex: 0x3FD39A)
        case .compass: return Color(hex: 0xE8B84A)
        default: return Color(hex: 0x5BC0EB)
        }
    }
    var track: Color { accent.opacity(0.2) }
    var hasRider: Bool { self == .boatLine || self == .waves }
}

extension Color {
    init(hex: UInt32) {
        self.init(red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }
}

private let ink = Color(hex: 0xF4F3EF)
private let dim = Color(hex: 0xF4F3EF).opacity(0.58)
private var theme: BoatsStyle { .current }

// MARK: - Timeline

struct BoatsEntry: TimelineEntry {
    let date: Date
    let s: BoatsSnapshot
}

struct BoatsProvider: TimelineProvider {
    func placeholder(in context: Context) -> BoatsEntry { BoatsEntry(date: .now, s: .preview) }
    func getSnapshot(in context: Context, completion: @escaping (BoatsEntry) -> Void) {
        let s = BoatsStore.load()
        completion(BoatsEntry(date: .now, s: context.isPreview && !s.active ? .preview : s))
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<BoatsEntry>) -> Void) {
        let s = BoatsStore.load()
        var entries = [BoatsEntry(date: .now, s: s)]
        if s.cardioIndex != nil && s.runningRest == nil {
            for k in 1...36 { entries.append(BoatsEntry(date: Date.now.addingTimeInterval(Double(k) * 5), s: s)) }
        }
        if let r = s.runningRest {
            // Numbers and the progress line count down by themselves; these extra entries move the compass needle
            // and the boat on the line in small steps, and flip to "Ready" when the rest ends.
            var d = Date.now.addingTimeInterval(5)
            while d < r.untilDate { entries.append(BoatsEntry(date: d, s: s)); d.addTimeInterval(5) }
            entries.append(BoatsEntry(date: r.untilDate, s: s))
        }
        completion(Timeline(entries: entries, policy: .never))
    }
}

extension BoatsSnapshot {
    static let preview: BoatsSnapshot = {
        var s = BoatsSnapshot(
            updatedAt: 0, active: true, title: "Push", startedAt: nil, idx: 1,
            exercises: [
                BoatsExercise(name: "Bench Press", equip: "barbell", cardio: false,
                              sets: Array(repeating: BoatsSet(w: "185", r: "8", done: true), count: 4)),
                BoatsExercise(name: "Incline Dumbbell Press", equip: "dumbbell", cardio: false,
                              sets: [BoatsSet(w: "60", r: "10", done: true), BoatsSet(w: "60", r: "10", done: false),
                                     BoatsSet(w: "60", r: "10", done: false)]),
                BoatsExercise(name: "Cable Fly", equip: "cable", cardio: false,
                              sets: Array(repeating: BoatsSet(w: "30", r: "12", done: false), count: 3)),
                BoatsExercise(name: "Overhead Press", equip: "barbell", cardio: false,
                              sets: Array(repeating: BoatsSet(w: "95", r: "8", done: false), count: 3)),
            ],
            rest: nil, restDefault: 90, unit: "lb")
        s.rest = BoatsRest(until: (Date.now.timeIntervalSince1970 + 70) * 1000, total: 90)
        return s
    }()

    var currentReps: String {
        guard let ex = current, let i = ex.currentSet else { return "" }
        let r = ex.sets[i].r.trimmingCharacters(in: .whitespaces)
        return r.isEmpty ? "0" : r
    }
    var currentWeight: String {
        guard let ex = current, let i = ex.currentSet else { return "" }
        let w = ex.sets[i].w.trimmingCharacters(in: .whitespaces)
        return w.isEmpty ? "" : "\(w) \(unit ?? "lb")"
    }
}

// MARK: - Pieces

struct BoatShape: Shape {
    func path(in r: CGRect) -> Path {
        let k = min(r.width, r.height) / 24
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: r.minX + x * k, y: r.minY + y * k) }
        var path = Path()
        path.move(to: p(2, 12)); path.addLine(to: p(9.2, 12)); path.addLine(to: p(12, 3.5)); path.addLine(to: p(14.8, 12))
        path.addLine(to: p(22, 12)); path.addLine(to: p(18.4, 18.5)); path.addLine(to: p(5.6, 18.5)); path.closeSubpath()
        return path
    }
}

struct BoatGlyph: View {
    var size: CGFloat = 13
    var color: Color = dim
    var body: some View {
        BoatShape().stroke(color, style: StrokeStyle(lineWidth: max(1.2, size / 9), lineJoin: .miter))
            .frame(width: size, height: size)
    }
}

private struct Wordmark: View {
    var body: some View {
        HStack(spacing: 5) {
            BoatGlyph(size: 13)
            Text("BOATS").font(.system(size: 11, weight: .black)).tracking(1.5).foregroundStyle(dim)
        }
    }
}

/// Style background: gradient plus the style's decoration (waves, radar, compass).
private struct StyleBackground: View {
    var fractionLeft: Double? = nil
    var date: Date = .now
    var sweep: ClosedRange<Date>? = nil
    /// Seconds per turn of the radar arm. nil = one slow turn over the whole rest (Live Activity, which can't get
    /// new timeline entries every few seconds).
    var sweepPeriod: TimeInterval? = nil
    var body: some View {
        ZStack {
            LinearGradient(colors: [theme.top, theme.bottom], startPoint: .top, endPoint: .bottom)
            switch theme {
            case .waves: WavesDeco()
            case .radar: RadarDeco(sweep: sweep, date: date, period: sweepPeriod).frame(width: 150, height: 150).offset(x: 30, y: -30).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
            case .compass: CompassDeco(fractionLeft: fractionLeft).frame(width: 130, height: 130).offset(x: 26, y: -26).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
            default: EmptyView()
            }
        }
    }
}

private struct WavesDeco: View {
    var body: some View {
        GeometryReader { g in
            let w = g.size.width, h = g.size.height
            ZStack {
                wave(w: w, h: h, base: h * 0.78, amp: 7, len: w / 2.2).fill(theme.accent.opacity(0.16))
                wave(w: w, h: h, base: h * 0.86, amp: 6, len: w / 1.8).fill(theme.accent.opacity(0.12))
            }
        }
    }
    private func wave(w: CGFloat, h: CGFloat, base: CGFloat, amp: CGFloat, len: CGFloat) -> Path {
        var p = Path(); p.move(to: CGPoint(x: 0, y: base))
        var x: CGFloat = 0
        while x <= w { p.addLine(to: CGPoint(x: x, y: base + sin(x / len * .pi * 2) * amp)); x += 4 }
        p.addLine(to: CGPoint(x: w, y: h)); p.addLine(to: CGPoint(x: 0, y: h)); p.closeSubpath()
        return p
    }
}

/// Radar rings with a sweeping arm and a fading trail, like the example page (owner, Dec 3: "not a circle that
/// fills in"). Widgets can't run free animations and the clock-hand rotation no longer builds, so the arm is made
/// only from timer progress rings (which move by themselves):
///  - TimerPie: a few concentric timer rings with the same timer = a filled wedge that grows from 12 o'clock.
///  - One turn = a bright wedge, then three copies that start a little later, painted in the background colour
///    (half see-through, then solid). They wipe the wedge out just behind the moving edge, which leaves a bright
///    arm with a fading tail that travels around.
///  - Each turn is drawn on top of the previous one, so turns chain smoothly. Home Screen widgets get a new
///    timeline entry every 5 s and draw the next few turns from it; the Live Activity does one turn per rest.
private struct RadarDeco: View {
    var sweep: ClosedRange<Date>? = nil
    var date: Date = .now
    var period: TimeInterval? = nil
    var body: some View {
        ZStack {
            if let r = sweep { RadarSweep(range: r, date: date, period: period).frame(width: 140, height: 140) }
            ForEach(1..<5, id: \.self) { i in
                Circle().stroke(theme.accent.opacity(0.16), lineWidth: 1).scaleEffect(CGFloat(i) / 4)
            }
            Rectangle().fill(theme.accent.opacity(0.12)).frame(height: 1)
            Rectangle().fill(theme.accent.opacity(0.12)).frame(width: 1)
            if sweep == nil {
                Circle().trim(from: 0, to: 0.2)
                    .fill(AngularGradient(colors: [theme.accent.opacity(0.0), theme.accent.opacity(0.35)], center: .center,
                                          startAngle: .degrees(0), endAngle: .degrees(72)))
                    .rotationEffect(.degrees(-90))
            }
            Circle().fill(theme.accent).frame(width: 5, height: 5).shadow(color: theme.accent, radius: 3)
        }
    }
}

/// Concentric timer rings sharing one timer: together they read as a filled wedge growing clockwise from 12.
private struct TimerPie: View {
    let range: ClosedRange<Date>
    let color: Color
    private static let sizes: [CGFloat] = [140, 105, 70, 35]
    var body: some View {
        ZStack {
            ForEach(Self.sizes, id: \.self) { d in
                ProgressView(timerInterval: range, countsDown: false, label: { EmptyView() }, currentValueLabel: { EmptyView() })
                    .progressViewStyle(.circular)
                    .tint(color)
                    .frame(width: d, height: d)
            }
        }
    }
}

private struct RadarSweep: View {
    let range: ClosedRange<Date>
    let date: Date
    let period: TimeInterval?
    /// How far behind the arm each wipe starts (share of one turn) and how strongly it wipes.
    private static let lags: [Double] = [0.08, 0.16, 0.26]
    private static let wipes: [Double] = [0.45, 0.7, 1.0]
    private var turn: TimeInterval { max(1, period ?? range.upperBound.timeIntervalSince(range.lowerBound)) }
    private var turns: [Int] {
        guard period != nil else { return [0] }
        let k = Int(floor(max(0, date.timeIntervalSince(range.lowerBound)) / turn))
        return Array(max(0, k - 1)...(k + 2)).filter { Double($0) * turn < range.upperBound.timeIntervalSince(range.lowerBound) }
    }
    var body: some View {
        ZStack {
            ForEach(turns, id: \.self) { k in
                OneTurn(start: range.lowerBound.addingTimeInterval(Double(k) * turn), turn: turn)
            }
        }
    }
    private struct OneTurn: View {
        let start: Date
        let turn: TimeInterval
        var body: some View {
            ZStack {
                TimerPie(range: start...start.addingTimeInterval(turn), color: theme.accent.opacity(0.5))
                ForEach(0..<RadarSweep.lags.count, id: \.self) { j in
                    let lag = RadarSweep.lags[j] * turn
                    TimerPie(range: start.addingTimeInterval(lag)...start.addingTimeInterval(turn + lag),
                             color: theme.top.opacity(RadarSweep.wipes[j]))
                }
            }
        }
    }
}

private struct CompassDeco: View {
    var fractionLeft: Double?
    var body: some View {
        ZStack {
            Circle().stroke(theme.accent.opacity(0.35), lineWidth: 1.5)
            ForEach(0..<24, id: \.self) { i in
                Rectangle().fill(theme.accent.opacity(i % 6 == 0 ? 0.6 : 0.3))
                    .frame(width: 1.5, height: i % 6 == 0 ? 10 : 6)
                    .offset(y: -58).rotationEffect(.degrees(Double(i) * 15))
            }
            Capsule().fill(theme.accent).frame(width: 3, height: 44).offset(y: -22)
                .rotationEffect(.degrees(-150 + 300 * (fractionLeft ?? 0.5)))
            Circle().fill(theme.accent).frame(width: 7, height: 7)
        }
    }
}

/// "Rest" row: label, progress line (moves by itself), countdown number. Shows "Ready" between rests.
private struct RestLine: View {
    let s: BoatsSnapshot
    let date: Date
    var numberSize: CGFloat = 20
    var stacked = false   // small widget: label + number on one line, progress line below

    var body: some View {
        if stacked {
            VStack(spacing: 6) {
                HStack { label; Spacer(); number }
                line
            }
        } else {
            HStack(spacing: 8) { label; line; number }
        }
    }

    private var label: some View { Text("Rest").font(.system(size: 11, weight: .bold)).foregroundStyle(dim) }

    @ViewBuilder private var number: some View {
        if let r = s.runningRest, r.untilDate > date {
            Text(timerInterval: r.startDate...r.untilDate, countsDown: true)
                .font(.system(size: numberSize, weight: .bold, design: .rounded)).monospacedDigit()
                .foregroundStyle(theme.accent).multilineTextAlignment(.trailing)
                .frame(width: numberSize * 2.6, alignment: .trailing)
        } else {
            Text("Ready").font(.system(size: numberSize * 0.8, weight: .bold, design: .rounded)).foregroundStyle(theme.accent)
        }
    }

    @ViewBuilder private var line: some View {
        if let r = s.runningRest, r.untilDate > date {
            ProgressView(timerInterval: r.startDate...r.untilDate, countsDown: true, label: { EmptyView() }, currentValueLabel: { EmptyView() })
                .tint(theme.accent)
                .overlay(alignment: .leading) {
                    if theme.hasRider {
                        GeometryReader { g in
                            BoatGlyph(size: 14, color: ink).offset(x: g.size.width * (1 - r.fractionLeft(at: date)) - 7, y: -12)
                        }
                    }
                }
        } else {
            Capsule().fill(theme.track).frame(height: 4).frame(maxWidth: .infinity)
        }
    }
}

/// Cardio: stopwatch counting up (by itself), goal, Start / Pause.
private struct CardioBlock: View {
    let ex: BoatsExercise
    let date: Date
    var size: CGFloat = 26

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Cardio").font(.system(size: 11, weight: .bold)).foregroundStyle(dim)
                Spacer()
                if let g = ex.goalMin, g > 0 { Text("Goal \(Int(g)) min").font(.system(size: 11)).foregroundStyle(dim) }
            }
            Group {
                if ex.cardioRunning {
                    Text(ex.cardioZero(at: date), style: .timer)
                } else {
                    Text(Self.clock(ex.cardioSeconds(at: date)))
                }
            }
            .font(.system(size: size, weight: .bold, design: .rounded)).monospacedDigit().foregroundStyle(theme.accent)
        }
    }

    static func clock(_ secs: Double) -> String {
        let t = Int(secs.rounded(.down)), h = t / 3600, m = (t % 3600) / 60, sec = t % 60
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, sec) : String(format: "%d:%02d", m, sec)
    }
}

private struct CardioButton: View {
    let running: Bool
    var height: CGFloat = 34
    var size: CGFloat = 15
    var body: some View {
        Button(intent: CardioToggleIntent()) {
            Text(running ? "Pause" : "Start").font(.system(size: size, weight: .heavy)).foregroundStyle(.black)
                .frame(maxWidth: .infinity, minHeight: height)
                .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(ink))
        }
        .buttonStyle(.plain)
    }
}

private struct LogButton: View {
    var height: CGFloat = 34
    var size: CGFloat = 15
    var body: some View {
        Button(intent: LogSetIntent()) {
            Text("Log").font(.system(size: size, weight: .heavy)).foregroundStyle(.black)
                .frame(maxWidth: .infinity, minHeight: height)
                .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(ink))
        }
        .buttonStyle(.plain)
    }
}

private struct ArrowButton<I: AppIntent>: View {
    let intent: I
    let symbol: String
    let enabled: Bool
    var body: some View {
        Button(intent: intent) {
            Image(systemName: symbol).font(.system(size: 17, weight: .bold))
                .foregroundStyle(enabled ? ink : ink.opacity(0.25))
                .frame(width: 40, height: 38)
                .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.white.opacity(0.1)))
        }
        .buttonStyle(.plain).disabled(!enabled)
    }
}

private struct NoWorkout: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Wordmark()
            Spacer(minLength: 0)
            Text("No workout").font(.headline).foregroundStyle(ink)
            Text("Tap to start one").font(.caption).foregroundStyle(dim)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}

private extension View {
    func boatsWidget(_ e: BoatsEntry) -> some View {
        containerBackground(for: .widget) { StyleBackground(fractionLeft: e.s.runningRest?.fractionLeft(at: e.date), date: e.date, sweep: e.s.runningRest.map { $0.startDate...$0.untilDate }, sweepPeriod: 4) }
            .widgetURL(BoatsShared.deepLink)
    }
}

// MARK: - Current set (small + medium)

struct CurrentSetWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "BoatsCurrentSet", provider: BoatsProvider()) { e in
            CurrentSetView(e: e).boatsWidget(e)
        }
        .configurationDisplayName("Current set")
        .description("The set you're on, your Rest timer and a Log button.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

private struct CurrentSetView: View {
    @Environment(\.widgetFamily) var family
    let e: BoatsEntry
    var s: BoatsSnapshot { e.s }

    var body: some View {
        if !s.active || s.current == nil {
            NoWorkout()
        } else if let ex = s.current {
            if family == .systemSmall { small(ex) } else { medium(ex) }
        }
    }

    private func detail(_ short: Bool) -> String {
        [s.setLabel, short ? s.setDetail.replacingOccurrences(of: " lb", with: "").replacingOccurrences(of: " kg", with: "") : s.setDetail]
            .filter { !$0.isEmpty }.joined(separator: " · ")
    }

    private func small(_ ex: BoatsExercise) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack { Wordmark(); Spacer(); Text(s.position).font(.system(size: 11)).foregroundStyle(dim) }
            Text(ex.name).font(.system(size: 15, weight: .bold)).foregroundStyle(ink).lineLimit(1).minimumScaleFactor(0.75)
            if ex.isCardio {
                CardioBlock(ex: ex, date: e.date, size: 24)
                Spacer(minLength: 4)
                CardioButton(running: ex.cardioRunning)
            } else {
                Text(detail(true)).font(.system(size: 12)).foregroundStyle(dim).lineLimit(1).minimumScaleFactor(0.8)
                RestLine(s: s, date: e.date, numberSize: 20, stacked: true).padding(.top, 2)
                Spacer(minLength: 4)
                if s.canLog { LogButton() }
            }
        }
    }

    private func medium(_ ex: BoatsExercise) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack { Wordmark(); Spacer(); Text(s.position).font(.system(size: 11)).foregroundStyle(dim) }
            HStack(spacing: 10) {
                ArrowButton(intent: PreviousExerciseIntent(), symbol: "chevron.left", enabled: s.previous != nil)
                VStack(alignment: .leading, spacing: 2) {
                    Text(ex.name).font(.system(size: 15, weight: .bold)).foregroundStyle(ink).lineLimit(1).minimumScaleFactor(0.75)
                    Text(detail(false)).font(.system(size: 12)).foregroundStyle(dim).lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                ArrowButton(intent: NextExerciseIntent(), symbol: "chevron.right", enabled: s.next != nil)
            }
            if ex.isCardio {
                HStack(alignment: .bottom, spacing: 12) {
                    CardioBlock(ex: ex, date: e.date, size: 24)
                    CardioButton(running: ex.cardioRunning, height: 40, size: 16).frame(width: 130)
                }
            } else {
                RestLine(s: s, date: e.date, numberSize: 20)
                Spacer(minLength: 0)
                if s.canLog { LogButton(height: 40, size: 16) }
            }
        }
    }
}

// MARK: - Workout (large): log reps right on the widget

struct WorkoutWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "BoatsWorkout", provider: BoatsProvider()) { e in
            WorkoutView(e: e).boatsWidget(e)
        }
        .configurationDisplayName("Workout")
        .description("Change reps, Log, and see your Rest timer and what's next.")
        .supportedFamilies([.systemLarge])
    }
}

private struct WorkoutView: View {
    let e: BoatsEntry
    var s: BoatsSnapshot { e.s }

    var body: some View {
        if !s.active || s.current == nil {
            NoWorkout()
        } else if let ex = s.current {
            VStack(alignment: .leading, spacing: 12) {
                HStack { Wordmark(); Spacer(); Text("Exercise \(s.position)").font(.system(size: 11)).foregroundStyle(dim) }
                HStack(spacing: 10) {
                    ArrowButton(intent: PreviousExerciseIntent(), symbol: "chevron.left", enabled: s.previous != nil)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(ex.name).font(.system(size: 16, weight: .bold)).foregroundStyle(ink).lineLimit(1).minimumScaleFactor(0.75)
                        Text([s.setLabel, s.currentWeight].filter { !$0.isEmpty }.joined(separator: " · "))
                            .font(.system(size: 12)).foregroundStyle(dim).lineLimit(1)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    ArrowButton(intent: NextExerciseIntent(), symbol: "chevron.right", enabled: s.next != nil)
                }
                if ex.isCardio {
                    HStack(alignment: .bottom, spacing: 12) {
                        CardioBlock(ex: ex, date: e.date, size: 34)
                        CardioButton(running: ex.cardioRunning, height: 44, size: 16).frame(width: 130)
                    }
                } else if s.canLog {
                    HStack(spacing: 12) {
                        stepButton("minus", -1)
                        VStack(spacing: 0) {
                            Text(s.currentReps).font(.system(size: 28, weight: .bold, design: .rounded)).monospacedDigit().foregroundStyle(ink)
                            Text("reps").font(.system(size: 11)).foregroundStyle(dim)
                        }
                        .frame(minWidth: 56)
                        stepButton("plus", 1)
                        LogButton(height: 44, size: 16)
                    }
                } else {
                    Text("All sets done").font(.system(size: 14, weight: .semibold)).foregroundStyle(dim)
                }
                RestLine(s: s, date: e.date, numberSize: 26)
                Spacer(minLength: 0)
                VStack(spacing: 4) {
                    if let n = s.next { upNext("Next: \(n.name)", n) }
                    if s.exercises.indices.contains(s.idx + 2) { let t = s.exercises[s.idx + 2]; upNext("Then: \(t.name)", t) }
                }
            }
        }
    }

    private func stepButton(_ symbol: String, _ delta: Int) -> some View {
        Button(intent: AdjustRepsIntent(delta: delta)) {
            Image(systemName: symbol).font(.system(size: 18, weight: .bold)).foregroundStyle(ink)
                .frame(width: 42, height: 42)
                .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.white.opacity(0.12)))
        }
        .buttonStyle(.plain)
    }

    private func upNext(_ title: String, _ ex: BoatsExercise) -> some View {
        HStack {
            Text(title).lineLimit(1)
            Spacer()
            Text(ex.isCardio ? "Cardio" : "\(ex.sets.count) sets")
        }
        .font(.system(size: 12)).foregroundStyle(dim)
    }
}

// MARK: - Live Activity (Lock Screen bar + Dynamic Island)

struct RestLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: RestActivityAttributes.self) { context in
            LiveLockView(state: context.state, stale: context.isStale)
                .padding(16)
                .background(StyleBackground(fractionLeft: nil, sweep: restRange(context.state, stale: context.isStale)))
                .activityBackgroundTint(theme.bottom)
                .activitySystemActionForegroundColor(ink)
                .widgetURL(BoatsShared.deepLink)
        } dynamicIsland: { context in
            let st = context.state
            let resting = restRange(st, stale: context.isStale)
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    HStack(spacing: 6) { BoatGlyph(size: 16, color: theme.accent); Text(resting != nil ? "Rest" : st.position).font(.caption.bold()).foregroundStyle(dim) }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    if let z = st.cardioZero, resting == nil {
                        Text(timerInterval: z...Date.distantFuture, countsDown: false).monospacedDigit().font(.title3.bold()).foregroundStyle(theme.accent)
                            .frame(maxWidth: 90, alignment: .trailing)
                    } else if let r = resting {
                        Text(timerInterval: r, countsDown: true).monospacedDigit().font(.title3.bold()).foregroundStyle(theme.accent)
                            .frame(maxWidth: 80, alignment: .trailing)
                    }
                }
                DynamicIslandExpandedRegion(.center) { Text(st.exercise).font(.headline).lineLimit(1) }
                DynamicIslandExpandedRegion(.bottom) { LiveButtons(state: st, resting: resting != nil) }
            } compactLeading: {
                BoatGlyph(size: 15, color: theme.accent)
            } compactTrailing: {
                if let r = resting {
                    Text(timerInterval: r, countsDown: true).monospacedDigit().foregroundStyle(theme.accent).frame(maxWidth: 44)
                } else if let z = st.cardioZero {
                    Text(timerInterval: z...Date.distantFuture, countsDown: false).monospacedDigit().foregroundStyle(theme.accent).frame(maxWidth: 52)
                } else {
                    Text(st.setLabel.replacingOccurrences(of: "Set ", with: "").replacingOccurrences(of: " of ", with: "/"))
                        .font(.caption.bold()).foregroundStyle(theme.accent).frame(maxWidth: 44)
                }
            } minimal: {
                if let r = resting {
                    ProgressView(timerInterval: r, countsDown: true, label: { EmptyView() }, currentValueLabel: { BoatGlyph(size: 11, color: theme.accent) })
                        .progressViewStyle(.circular).tint(theme.accent)
                } else {
                    BoatGlyph(size: 14, color: theme.accent)
                }
            }
            .keylineTint(theme.accent)
            .widgetURL(BoatsShared.deepLink)
        }
    }
}

private func restRange(_ st: RestActivityAttributes.ContentState, stale: Bool) -> ClosedRange<Date>? {
    guard !stale, let end = st.restUntil, let start = st.restStart, end > Date(), start <= end else { return nil }
    return start...end
}

private struct LiveLockView: View {
    let state: RestActivityAttributes.ContentState
    let stale: Bool

    var body: some View {
        let resting = restRange(state, stale: stale)
        if let z = state.cardioZero, resting == nil {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack { Wordmark(); Text(state.position).font(.system(size: 11)).foregroundStyle(dim) }
                        Text(state.exercise).font(.headline).foregroundStyle(ink).lineLimit(1)
                        Text(["Cardio", state.cardioGoal].compactMap { $0 }.joined(separator: " · ")).font(.caption).foregroundStyle(dim)
                    }
                    Spacer()
                    Text(timerInterval: z...Date.distantFuture, countsDown: false)
                        .font(.system(size: 40, weight: .bold, design: .rounded)).monospacedDigit().foregroundStyle(theme.accent)
                        .multilineTextAlignment(.trailing).frame(maxWidth: 150, alignment: .trailing)
                }
                Button(intent: CardioToggleIntent()) {
                    Text("Pause").font(.system(size: 15, weight: .bold)).foregroundStyle(.black)
                        .frame(maxWidth: .infinity, minHeight: 38)
                        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(ink))
                }.buttonStyle(.plain)
            }
        } else {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack { Wordmark(); Text(state.position).font(.system(size: 11)).foregroundStyle(dim) }
                    Text(state.exercise).font(.headline).foregroundStyle(ink).lineLimit(1)
                    Text(resting != nil ? "Rest · up next: \(state.setLabel)" : [state.setLabel, state.setDetail].filter { !$0.isEmpty }.joined(separator: " · "))
                        .font(.caption).foregroundStyle(dim).lineLimit(1)
                }
                Spacer()
                if let r = resting {
                    Text(timerInterval: r, countsDown: true)
                        .font(.system(size: 40, weight: .bold, design: .rounded)).monospacedDigit().foregroundStyle(theme.accent)
                        .multilineTextAlignment(.trailing).frame(maxWidth: 120, alignment: .trailing)
                }
            }
            if let r = resting {
                ProgressView(timerInterval: r, countsDown: true, label: { EmptyView() }, currentValueLabel: { EmptyView() })
                    .tint(theme.accent)
            }
            LiveButtons(state: state, resting: resting != nil)
        }
        }
    }
}

private struct LiveButtons: View {
    let state: RestActivityAttributes.ContentState
    let resting: Bool

    var body: some View {
        HStack(spacing: 8) {
            if resting {
                Button(intent: AddRestIntent()) { pill("+15s", filled: false) }.buttonStyle(.plain)
                Button(intent: SkipRestIntent()) { pill("Skip", filled: true) }.buttonStyle(.plain)
            } else {
                Button(intent: NextExerciseIntent()) { pill("Next", filled: false) }.buttonStyle(.plain)
                if state.canLog { Button(intent: LogSetIntent()) { pill("Log", filled: true) }.buttonStyle(.plain) }
            }
        }
    }

    private func pill(_ title: String, filled: Bool) -> some View {
        Text(title).font(.system(size: 15, weight: .bold)).foregroundStyle(filled ? Color.black : ink)
            .frame(maxWidth: .infinity, minHeight: 38)
            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(filled ? ink : Color.white.opacity(0.14)))
    }
}
