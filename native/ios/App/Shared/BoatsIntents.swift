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
