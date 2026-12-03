// BOATS — Lock Screen / Dynamic Island Live Activity: the data model and start/update/end logic.
// Target membership: App AND BoatsWidgets.
//
// One Live Activity per workout. It appears when the first rest starts, shows the rest countdown
// while resting, and the set you're on (with a "Log set" button) the rest of the time. It ends when
// the workout ends.

import Foundation
import ActivityKit

struct RestActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var restUntil: Date?
        var restStart: Date?
        var exercise: String
        var position: String       // "2 of 6"
        var setLabel: String       // "Set 3 of 4"
        var setDetail: String      // "135 lb × 10"
        var nextExercise: String?
        var canLog: Bool
        var cardioZero: Date? = nil    // cardio stopwatch running: the moment it read 0:00
        var cardioGoal: String? = nil  // "Goal 20 min"
    }
    var title: String              // "Push day"
}

extension RestActivityAttributes.ContentState {
    init(_ s: BoatsSnapshot) {
        let rest = s.runningRest
        if let ci = s.cardioIndex, rest == nil {
            let ex = s.exercises[ci]
            self.init(restUntil: nil, restStart: nil, exercise: ex.name, position: "\(ci + 1) of \(s.exercises.count)",
                      setLabel: "Cardio", setDetail: "", nextExercise: nil, canLog: false,
                      cardioZero: ex.cardioZero(), cardioGoal: (ex.goalMin ?? 0) > 0 ? "Goal \(Int(ex.goalMin!)) min" : nil)
            return
        }
        // While resting, show the exercise you just logged (not the card you swiped to).
        let ex = rest != nil ? s.restExercise : s.current
        self.init(restUntil: rest?.untilDate, restStart: rest?.startDate,
                  exercise: ex?.name ?? "Workout", position: s.position,
                  setLabel: rest != nil ? s.afterRestLabel : s.setLabel, setDetail: rest != nil ? "" : s.setDetail,
                  nextExercise: s.next?.name, canLog: s.canLog)
    }
}

enum BoatsLive {
    static func sync(_ s: BoatsSnapshot) async {
        let running = Activity<RestActivityAttributes>.activities

        guard s.active else {
            for a in running { await a.end(nil, dismissalPolicy: .immediate) }
            return
        }

        let state = RestActivityAttributes.ContentState(s)
        // When the rest ends the system marks the content "stale" and the view switches to the set view.
        let content = ActivityContent(state: state, staleDate: state.restUntil)

        if let a = running.first {
            await a.update(content)
            for extra in running.dropFirst() { await extra.end(nil, dismissalPolicy: .immediate) }
        } else if s.runningRest != nil || s.cardioIndex != nil, ActivityAuthorizationInfo().areActivitiesEnabled {
            // Start at the first rest (or when a cardio stopwatch starts), not the moment a workout opens.
            _ = try? Activity.request(attributes: RestActivityAttributes(title: s.title ?? "Workout"),
                                      content: content, pushType: nil)
        }
    }
}
