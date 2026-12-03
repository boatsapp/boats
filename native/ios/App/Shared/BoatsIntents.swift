// BOATS — buttons on widgets and the Live Activity.
// Target membership: App AND BoatsWidgets.
//
// They are LiveActivityIntents, so iOS runs them inside the app's process (in the background, the app
// doesn't open). That lets one tap mark the set done, start the rest timer, update the Live Activity,
// schedule the "Rest over" alert and refresh the widgets.

import AppIntents

struct LogSetIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Log set"
    static let description = IntentDescription("Marks the set you're on as done and starts your rest timer.")
    static let isDiscoverable = false
    init() {}
    func perform() async throws -> some IntentResult {
        await BoatsActions.apply(.log)
        return .result()
    }
}

struct NextExerciseIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Next exercise"
    static let isDiscoverable = false
    init() {}
    func perform() async throws -> some IntentResult {
        await BoatsActions.apply(.next)
        return .result()
    }
}

struct PreviousExerciseIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Previous exercise"
    static let isDiscoverable = false
    init() {}
    func perform() async throws -> some IntentResult {
        await BoatsActions.apply(.previous)
        return .result()
    }
}

struct SkipRestIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Skip rest"
    static let isDiscoverable = false
    init() {}
    func perform() async throws -> some IntentResult {
        await BoatsActions.apply(.restSkip)
        return .result()
    }
}

struct AddRestIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Add 15 seconds"
    static let isDiscoverable = false
    init() {}
    func perform() async throws -> some IntentResult {
        await BoatsActions.apply(.restAdd15)
        return .result()
    }
}

/// − / + on the large widget: changes the reps for the set you're on (logged with Log).
struct AdjustRepsIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Change reps"
    static let isDiscoverable = false
    @Parameter(title: "Change") var delta: Int
    init() {}
    init(delta: Int) { self.delta = delta }
    func perform() async throws -> some IntentResult {
        await BoatsActions.apply(.reps(delta))
        return .result()
    }
}

/// Start / pause the cardio stopwatch from a widget or the Lock Screen.
struct CardioToggleIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Start or pause cardio"
    static let isDiscoverable = false
    init() {}
    func perform() async throws -> some IntentResult {
        await BoatsActions.apply(.cardio)
        return .result()
    }
}
