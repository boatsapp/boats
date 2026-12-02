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
    }
    var title: String              // "Push day"
}

extension RestActivityAttributes.ContentState {
    init(_ s: BoatsSnapshot) {
        let rest = s.runningRest
        self.init(restUntil: rest?.untilDate, restStart: rest?.startDate,
                  exercise: s.current?.name ?? "Workout", position: s.position,
                  setLabel: s.setLabel, setDetail: s.setDetail,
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
        } else if s.runningRest != nil, ActivityAuthorizationInfo().areActivitiesEnabled {
            // Start only once the first rest begins, so it doesn't pop up the moment a workout opens.
            _ = try? Activity.request(attributes: RestActivityAttributes(title: s.title ?? "Workout"),
                                      content: content, pushType: nil)
        }
    }
}
