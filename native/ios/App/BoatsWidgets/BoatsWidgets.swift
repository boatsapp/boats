// BOATS — home-screen + Lock Screen widgets and the Live Activity look.
// Target membership: BoatsWidgets only. (Replace the files Xcode generates for the new widget target.)

import WidgetKit
import SwiftUI
import AppIntents

// MARK: - Bundle

@main
struct BoatsWidgetBundle: WidgetBundle {
    var body: some Widget {
        RestTimerWidget()
        CurrentSetWidget()
        ExerciseNavWidget()
        RestLiveActivity()
    }
}

// MARK: - Timeline (one provider for all three widgets)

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
        // Redraw once more when the rest ends, so the widget flips from the countdown to "Next set".
        if let r = s.runningRest { entries.append(BoatsEntry(date: r.untilDate, s: s)) }
        // The app asks for a reload whenever the workout changes, so no polling is needed.
        completion(Timeline(entries: entries, policy: .never))
    }
}

extension BoatsSnapshot {
    static let preview = BoatsSnapshot(
        updatedAt: 0, active: true, title: "Push", startedAt: nil, idx: 1,
        exercises: [
            BoatsExercise(name: "Bench Press", equip: "barbell", cardio: false,
                          sets: Array(repeating: BoatsSet(w: "185", r: "8", done: true), count: 4)),
            BoatsExercise(name: "Incline Dumbbell Press", equip: "dumbbell", cardio: false,
                          sets: [BoatsSet(w: "60", r: "10", done: true), BoatsSet(w: "60", r: "10", done: false),
                                 BoatsSet(w: "60", r: "10", done: false)]),
            BoatsExercise(name: "Cable Fly", equip: "cable", cardio: false,
                          sets: Array(repeating: BoatsSet(w: "30", r: "12", done: false), count: 3)),
        ],
        rest: nil, restDefault: 90, unit: "lb")
}

// MARK: - Shared pieces

private let ink = Color.white
private let dim = Color.white.opacity(0.55)

private struct Wordmark: View {
    var body: some View {
        Text("BOATS").font(.system(size: 11, weight: .black)).tracking(1.5).foregroundStyle(dim)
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

/// Counts down by itself (the system animates it; no app code runs every second).
private struct RestCountdown: View {
    let rest: BoatsRest
    var font: Font = .system(size: 34, weight: .bold, design: .rounded)
    var body: some View {
        Text(timerInterval: rest.startDate...rest.untilDate, countsDown: true)
            .font(font).monospacedDigit().foregroundStyle(ink)
    }
}

private struct SetDots: View {
    let ex: BoatsExercise
    var body: some View {
        HStack(spacing: 4) {
            ForEach(Array(ex.sets.enumerated()), id: \.offset) { i, set in
                Circle()
                    .strokeBorder(ink.opacity(i == ex.currentSet ? 1 : 0.35), lineWidth: 1.5)
                    .background(Circle().fill(set.done ? ink : .clear))
                    .frame(width: 9, height: 9)
            }
        }
    }
}

private struct LogButton: View {
    var compact = false
    var body: some View {
        Button(intent: LogSetIntent()) {
            Label(compact ? "Log" : "Log set", systemImage: "checkmark")
                .font(.system(size: 13, weight: .bold))
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .tint(.white)
        .foregroundStyle(.black)
    }
}

private extension View {
    func boatsBackground() -> some View {
        containerBackground(for: .widget) { Color(red: 0.04, green: 0.04, blue: 0.035) }
            .widgetURL(BoatsShared.deepLink)
    }
}

// MARK: - 1. Rest timer

struct RestTimerWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "BoatsRestTimer", provider: BoatsProvider()) { e in
            RestTimerView(s: e.s).boatsBackground()
        }
        .configurationDisplayName("Rest timer")
        .description("Your rest countdown between sets.")
        .supportedFamilies([.systemSmall, .accessoryCircular, .accessoryRectangular, .accessoryInline])
    }
}

private struct RestTimerView: View {
    @Environment(\.widgetFamily) var family
    let s: BoatsSnapshot

    var body: some View {
        switch family {
        case .accessoryCircular:
            if let r = s.runningRest {
                ProgressView(timerInterval: r.startDate...r.untilDate, countsDown: true) {
                    Image(systemName: "timer")
                } currentValueLabel: {
                    Text(timerInterval: r.startDate...r.untilDate, countsDown: true).monospacedDigit()
                }
                .progressViewStyle(.circular)
            } else {
                ZStack {
                    AccessoryWidgetBackground()
                    Image(systemName: s.active ? "figure.strengthtraining.traditional" : "sailboat")
                }
            }
        case .accessoryRectangular:
            VStack(alignment: .leading) {
                if let r = s.runningRest {
                    Text("Rest").font(.caption2.bold())
                    RestCountdown(rest: r, font: .title2.bold())
                } else if s.active {
                    Text(s.current?.name ?? "Workout").font(.headline).lineLimit(1)
                    Text(s.setLabel).font(.caption)
                } else {
                    Text("BOATS").font(.headline)
                    Text("No workout").font(.caption)
                }
            }
        case .accessoryInline:
            if let r = s.runningRest {
                Text(timerInterval: r.startDate...r.untilDate, countsDown: true)
            } else {
                Text(s.active ? "\(s.current?.name ?? "Workout") · \(s.setLabel)" : "BOATS")
            }
        default:
            if !s.active {
                NoWorkout()
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    Wordmark()
                    Spacer(minLength: 0)
                    if let r = s.runningRest {
                        Text("REST").font(.caption2.bold()).foregroundStyle(dim)
                        RestCountdown(rest: r)
                        ProgressView(timerInterval: r.startDate...r.untilDate, countsDown: true, label: { EmptyView() },
                                     currentValueLabel: { EmptyView() })
                            .tint(.white)
                    } else {
                        Text("Ready").font(.title2.bold()).foregroundStyle(ink)
                        Text(s.setLabel).font(.caption).foregroundStyle(dim)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            }
        }
    }
}

// MARK: - 2. Current set (tap to log)

struct CurrentSetWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "BoatsCurrentSet", provider: BoatsProvider()) { e in
            CurrentSetView(s: e.s).boatsBackground()
        }
        .configurationDisplayName("Current set")
        .description("The set you're on. Tap Log set when you finish it.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

private struct CurrentSetView: View {
    @Environment(\.widgetFamily) var family
    let s: BoatsSnapshot

    var body: some View {
        if !s.active || s.current == nil {
            NoWorkout()
        } else if let ex = s.current {
            VStack(alignment: .leading, spacing: 6) {
                HStack { Wordmark(); Spacer(); Text(s.position).font(.caption2).foregroundStyle(dim) }
                Text(ex.name).font(.headline).foregroundStyle(ink).lineLimit(2).minimumScaleFactor(0.8)
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(s.setLabel).font(.caption.bold()).foregroundStyle(ink)
                        if !s.setDetail.isEmpty { Text(s.setDetail).font(.caption).foregroundStyle(dim) }
                    }
                    Spacer(minLength: 0)
                    if family == .systemMedium, let r = s.runningRest {
                        RestCountdown(rest: r, font: .system(size: 26, weight: .bold, design: .rounded))
                    }
                }
                SetDots(ex: ex)
                Spacer(minLength: 0)
                if s.canLog { LogButton(compact: family == .systemSmall) }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
    }
}

// MARK: - 3. Next / previous exercise

struct ExerciseNavWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "BoatsExerciseNav", provider: BoatsProvider()) { e in
            ExerciseNavView(s: e.s).boatsBackground()
        }
        .configurationDisplayName("Exercises")
        .description("Step through today's exercises and log sets.")
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}

private struct ExerciseNavView: View {
    @Environment(\.widgetFamily) var family
    let s: BoatsSnapshot

    var body: some View {
        if !s.active || s.current == nil {
            NoWorkout()
        } else if let ex = s.current {
            VStack(alignment: .leading, spacing: 8) {
                HStack { Wordmark(); Spacer(); Text(s.position).font(.caption2).foregroundStyle(dim) }
                HStack(spacing: 8) {
                    Button(intent: PreviousExerciseIntent()) { Image(systemName: "chevron.left").frame(width: 28, height: 44) }
                        .buttonStyle(.plain).foregroundStyle(s.previous == nil ? dim.opacity(0.4) : ink)
                        .disabled(s.previous == nil)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(ex.name).font(.headline).foregroundStyle(ink).lineLimit(1).minimumScaleFactor(0.75)
                        Text([s.setLabel, s.setDetail].filter { !$0.isEmpty }.joined(separator: " · "))
                            .font(.caption).foregroundStyle(dim).lineLimit(1)
                        SetDots(ex: ex)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    Button(intent: NextExerciseIntent()) { Image(systemName: "chevron.right").frame(width: 28, height: 44) }
                        .buttonStyle(.plain).foregroundStyle(s.next == nil ? dim.opacity(0.4) : ink)
                        .disabled(s.next == nil)
                }
                if family == .systemLarge {
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(Array(s.exercises.enumerated()), id: \.offset) { i, e in
                            HStack {
                                Text(e.name).font(.subheadline.weight(i == s.idx ? .bold : .regular))
                                    .foregroundStyle(i == s.idx ? ink : dim).lineLimit(1)
                                Spacer()
                                Text(e.isCardio ? "Cardio" : "\(e.doneCount)/\(e.sets.count)").font(.caption).foregroundStyle(dim)
                            }
                        }
                    }
                    .padding(.top, 4)
                }
                Spacer(minLength: 0)
                HStack {
                    if let r = s.runningRest {
                        RestCountdown(rest: r, font: .system(size: 22, weight: .bold, design: .rounded))
                        Spacer()
                    } else if let n = s.next {
                        Text("Next: \(n.name)").font(.caption).foregroundStyle(dim).lineLimit(1)
                        Spacer()
                    }
                    if s.canLog { LogButton().frame(maxWidth: 130) }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
    }
}

// MARK: - Live Activity (Lock Screen + Dynamic Island)

struct RestLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: RestActivityAttributes.self) { context in
            LiveLockView(state: context.state, stale: context.isStale)
                .padding(16)
                .activityBackgroundTint(Color(red: 0.04, green: 0.04, blue: 0.035))
                .activitySystemActionForegroundColor(.white)
                .widgetURL(BoatsShared.deepLink)
        } dynamicIsland: { context in
            let st = context.state
            let resting = restRange(st, stale: context.isStale)
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Label(resting != nil ? "Rest" : st.position, systemImage: resting != nil ? "timer" : "dumbbell.fill")
                        .font(.caption.bold()).foregroundStyle(dim)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    if let r = resting {
                        Text(timerInterval: r, countsDown: true).monospacedDigit().font(.title3.bold())
                            .frame(maxWidth: 80, alignment: .trailing)
                    }
                }
                DynamicIslandExpandedRegion(.center) {
                    Text(st.exercise).font(.headline).lineLimit(1)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    LiveButtons(state: st, resting: resting != nil)
                }
            } compactLeading: {
                Image(systemName: resting != nil ? "timer" : "dumbbell.fill").foregroundStyle(.white)
            } compactTrailing: {
                if let r = resting {
                    Text(timerInterval: r, countsDown: true).monospacedDigit().frame(maxWidth: 44)
                } else {
                    Text(st.setLabel.replacingOccurrences(of: "Set ", with: "").replacingOccurrences(of: " of ", with: "/"))
                        .font(.caption.bold()).frame(maxWidth: 44)
                }
            } minimal: {
                if let r = resting {
                    Text(timerInterval: r, countsDown: true).monospacedDigit().font(.caption2)
                } else {
                    Image(systemName: "dumbbell.fill")
                }
            }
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
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(resting != nil ? "REST" : "BOATS · \(state.position)")
                        .font(.caption2.bold()).tracking(1).foregroundStyle(dim)
                    Text(state.exercise).font(.headline).foregroundStyle(ink).lineLimit(1)
                    Text(resting != nil ? "Up next: \(state.setLabel)" : [state.setLabel, state.setDetail].filter { !$0.isEmpty }.joined(separator: " · "))
                        .font(.caption).foregroundStyle(dim).lineLimit(1)
                }
                Spacer()
                if let r = resting {
                    Text(timerInterval: r, countsDown: true)
                        .font(.system(size: 40, weight: .bold, design: .rounded)).monospacedDigit().foregroundStyle(ink)
                        .multilineTextAlignment(.trailing).frame(maxWidth: 120, alignment: .trailing)
                }
            }
            if let r = resting {
                ProgressView(timerInterval: r, countsDown: true, label: { EmptyView() }, currentValueLabel: { EmptyView() })
                    .tint(.white)
            }
            LiveButtons(state: state, resting: resting != nil)
        }
    }
}

private struct LiveButtons: View {
    let state: RestActivityAttributes.ContentState
    let resting: Bool

    var body: some View {
        HStack(spacing: 8) {
            if resting {
                Button(intent: AddRestIntent()) { Text("+15s").frame(maxWidth: .infinity) }
                    .buttonStyle(.bordered).tint(.white)
                Button(intent: SkipRestIntent()) { Text("Skip rest").frame(maxWidth: .infinity) }
                    .buttonStyle(.borderedProminent).tint(.white).foregroundStyle(.black)
            } else {
                Button(intent: NextExerciseIntent()) { Label("Next", systemImage: "chevron.right").frame(maxWidth: .infinity) }
                    .buttonStyle(.bordered).tint(.white)
                if state.canLog {
                    Button(intent: LogSetIntent()) { Label("Log set", systemImage: "checkmark").frame(maxWidth: .infinity) }
                        .buttonStyle(.borderedProminent).tint(.white).foregroundStyle(.black)
                }
            }
        }
        .font(.system(size: 14, weight: .bold))
    }
}
