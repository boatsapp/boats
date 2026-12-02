// BOATS — data shared between the iPhone app and its widgets / Live Activity.
// Target membership: App AND BoatsWidgets (tick both in Xcode's File inspector).
//
// How it works: the web app (running inside the native shell) sends a small JSON "snapshot" of the
// workout in progress through the BoatsWidget plugin. It is stored in the App Group
// (group.app.carrytheboats) so the widgets can read it. Taps on widget buttons change the snapshot
// right away (so the widget updates instantly) and also queue an "action" that the web app applies
// the next time it runs.

import Foundation
import WidgetKit
import UserNotifications

enum BoatsShared {
    static let appGroup = "group.app.carrytheboats"
    static let snapshotKey = "boats.snapshot.v1"
    static let actionsKey = "boats.actions.v1"
    static let restNoteId = "boats-rest"
    /// Posted (cross-process) whenever a widget button queued an action.
    static let darwinNote = "app.carrytheboats.widgetAction"
    static let deepLink = URL(string: "boats://session")!

    static var defaults: UserDefaults { UserDefaults(suiteName: appGroup) ?? .standard }
}

// MARK: - Snapshot (written by the web app, read by widgets)

struct BoatsSet: Codable, Hashable {
    var w: String          // weight as typed ("135"), may be empty
    var r: String          // reps (done or target), may be empty
    var done: Bool
}

struct BoatsExercise: Codable, Hashable {
    var name: String
    var equip: String?
    var cardio: Bool?
    var sets: [BoatsSet]

    var isCardio: Bool { cardio ?? false }
    var currentSet: Int? { sets.firstIndex { !$0.done } }
    var doneCount: Int { sets.filter(\.done).count }
}

struct BoatsRest: Codable, Hashable {
    var until: Double      // ms since 1970 (JavaScript Date.now())
    var total: Double      // seconds

    var untilDate: Date { Date(timeIntervalSince1970: until / 1000) }
    var startDate: Date { untilDate.addingTimeInterval(-max(1, total)) }
    var isRunning: Bool { untilDate > Date() }
    /// 1 at the start of the rest, 0 when it ends.
    func fractionLeft(at date: Date) -> Double { max(0, min(1, untilDate.timeIntervalSince(date) / max(1, total))) }
}

struct BoatsSnapshot: Codable {
    var v: Int = 1
    var updatedAt: Double
    var active: Bool
    var id: String?             // workout id, so taps never land on a different workout
    var title: String?
    var startedAt: Double?
    var idx: Int
    var exercises: [BoatsExercise]
    var rest: BoatsRest?
    var restDefault: Double      // seconds between sets (Settings → Rest)
    var unit: String?            // "lb" or "kg"

    static let empty = BoatsSnapshot(updatedAt: 0, active: false, id: nil, title: nil, startedAt: nil, idx: 0,
                                     exercises: [], rest: nil, restDefault: 90, unit: "lb")

    var current: BoatsExercise? { exercises.indices.contains(idx) ? exercises[idx] : nil }
    var previous: BoatsExercise? { exercises.indices.contains(idx - 1) ? exercises[idx - 1] : nil }
    var next: BoatsExercise? { exercises.indices.contains(idx + 1) ? exercises[idx + 1] : nil }
    var position: String { exercises.isEmpty ? "" : "\(min(idx + 1, exercises.count)) of \(exercises.count)" }
    var runningRest: BoatsRest? { (rest?.isRunning ?? false) ? rest : nil }

    /// "Set 2 of 4" (or "All sets done").
    var setLabel: String {
        guard let ex = current else { return "" }
        if ex.isCardio { return "Cardio" }
        guard let i = ex.currentSet else { return "All sets done" }
        return "Set \(i + 1) of \(ex.sets.count)"
    }

    /// "135 lb × 10" for the set you're on.
    var setDetail: String {
        guard let ex = current, !ex.isCardio, let i = ex.currentSet else { return "" }
        let s = ex.sets[i]
        let w = s.w.trimmingCharacters(in: .whitespaces)
        let r = s.r.trimmingCharacters(in: .whitespaces)
        switch (w.isEmpty, r.isEmpty) {
        case (false, false): return "\(w) \(unit ?? "lb") × \(r)"
        case (false, true):  return "\(w) \(unit ?? "lb")"
        case (true, false):  return "\(r) reps"
        default:             return ""
        }
    }

    var canLog: Bool { active && !(current?.isCardio ?? true) && current?.currentSet != nil }
}

// MARK: - Actions (queued by widget buttons, applied by the web app)

struct BoatsAction: Codable {
    var t: String          // "log" | "go" | "rest-skip" | "rest-add"
    var wid: String?       // workout id from the snapshot
    var ex: Int?
    var set: Int?
    var at: Double         // ms since 1970
    var r: Int? = nil      // reps: on "log" the reps used, on "reps" the new value for that set

    var dictionary: [String: Any] {
        var d: [String: Any] = ["t": t, "at": at]
        if let ex { d["ex"] = ex }
        if let set { d["set"] = set }
        if let wid { d["wid"] = wid }
        if let r { d["r"] = r }
        return d
    }
}

// MARK: - Storage

enum BoatsStore {
    static func load() -> BoatsSnapshot {
        guard let data = BoatsShared.defaults.data(forKey: BoatsShared.snapshotKey),
              let s = try? JSONDecoder().decode(BoatsSnapshot.self, from: data) else { return .empty }
        return s
    }

    static func save(_ s: BoatsSnapshot) {
        if let data = try? JSONEncoder().encode(s) { BoatsShared.defaults.set(data, forKey: BoatsShared.snapshotKey) }
    }

    static func queue(_ a: BoatsAction) {
        var list = pending()
        list.append(a)
        if let data = try? JSONEncoder().encode(Array(list.suffix(50))) {
            BoatsShared.defaults.set(data, forKey: BoatsShared.actionsKey)
        }
    }

    static func pending() -> [BoatsAction] {
        guard let data = BoatsShared.defaults.data(forKey: BoatsShared.actionsKey),
              let list = try? JSONDecoder().decode([BoatsAction].self, from: data) else { return [] }
        return list
    }

    /// Returns queued actions and clears the queue.
    static func drain() -> [BoatsAction] {
        let list = pending()
        BoatsShared.defaults.removeObject(forKey: BoatsShared.actionsKey)
        return list
    }

    static func clear() {
        BoatsShared.defaults.removeObject(forKey: BoatsShared.snapshotKey)
        BoatsShared.defaults.removeObject(forKey: BoatsShared.actionsKey)
    }

    static func pingApp() {
        CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(),
                                             CFNotificationName(BoatsShared.darwinNote as CFString), nil, nil, true)
    }
}

// MARK: - "Rest over" alert when the app is closed (local notification, not audio)

enum BoatsAlerts {
    static func syncRest(_ s: BoatsSnapshot) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [BoatsShared.restNoteId])
        guard s.active, let rest = s.runningRest else { return }
        let content = UNMutableNotificationContent()
        content.title = "Rest over"
        let next = [s.current?.name, s.setLabel].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " · ")
        content.body = next.isEmpty ? "Next set." : "Next: \(next)"
        content.sound = .default
        content.interruptionLevel = .timeSensitive
        let secs = max(1, rest.untilDate.timeIntervalSinceNow)
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: secs, repeats: false)
        center.add(UNNotificationRequest(identifier: BoatsShared.restNoteId, content: content, trigger: trigger))
    }
}

// MARK: - Changes made from widget / Live Activity buttons

enum BoatsWidgetChange: Equatable { case log, next, previous, restSkip, restAdd15, reps(Int) }

enum BoatsActions {
    /// Applies a button tap to the stored snapshot, queues it for the web app, and refreshes everything.
    static func apply(_ change: BoatsWidgetChange) async {
        var s = BoatsStore.load()
        guard s.active else { return }
        let now = Date().timeIntervalSince1970 * 1000

        switch change {
        case .log:
            guard s.canLog, let i = s.current?.currentSet else { return }
            s.exercises[s.idx].sets[i].done = true
            s.rest = BoatsRest(until: now + s.restDefault * 1000, total: s.restDefault)
            BoatsStore.queue(BoatsAction(t: "log", wid: s.id, ex: s.idx, set: i, at: now, r: Int(s.exercises[s.idx].sets[i].r)))
        case .reps(let delta):
            guard s.canLog, let i = s.current?.currentSet else { return }
            let reps = max(0, min(99, (Int(s.exercises[s.idx].sets[i].r) ?? 0) + delta))
            s.exercises[s.idx].sets[i].r = String(reps)
            BoatsStore.queue(BoatsAction(t: "reps", wid: s.id, ex: s.idx, set: i, at: now, r: reps))
        case .next, .previous:
            let to = s.idx + (change == .next ? 1 : -1)
            guard s.exercises.indices.contains(to) else { return }
            s.idx = to
            BoatsStore.queue(BoatsAction(t: "go", wid: s.id, ex: to, set: nil, at: now))
        case .restSkip:
            s.rest = nil
            BoatsStore.queue(BoatsAction(t: "rest-skip", wid: s.id, ex: nil, set: nil, at: now))
        case .restAdd15:
            guard var r = s.runningRest else { return }
            r.until += 15000; r.total += 15
            s.rest = r
            BoatsStore.queue(BoatsAction(t: "rest-add", wid: s.id, ex: nil, set: nil, at: now))
        }

        s.updatedAt = now
        BoatsStore.save(s)
        WidgetCenter.shared.reloadAllTimelines()
        if case .reps = change { BoatsStore.pingApp(); return }   // reps only: no rest / Live Activity change
        BoatsAlerts.syncRest(s)
        await BoatsLive.sync(s)
        BoatsStore.pingApp()
    }
}
