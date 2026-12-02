// BOATS — Apple Health: read today's steps (for the step goal). Read-only; BOATS never writes to Health.
// Target membership: App only. Needs the HealthKit capability + NSHealthShareUsageDescription.
//
// JavaScript (window.Capacitor.Plugins.BoatsHealth):
//   isAvailable()   -> { available }
//   requestSteps()  shows Apple's Health permission sheet (once) -> { asked }
//   todaySteps()    -> { steps }   (0 if the person said no; Apple doesn't tell apps about read refusals)

import Foundation
import Capacitor
import HealthKit

@objc(BoatsHealthPlugin)
public class BoatsHealthPlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "BoatsHealthPlugin"
    public let jsName = "BoatsHealth"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "isAvailable", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "requestSteps", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "todaySteps", returnType: CAPPluginReturnPromise),
    ]

    private let store = HKHealthStore()
    private var stepType: HKQuantityType { HKQuantityType(.stepCount) }

    @objc func isAvailable(_ call: CAPPluginCall) {
        call.resolve(["available": HKHealthStore.isHealthDataAvailable()])
    }

    @objc func requestSteps(_ call: CAPPluginCall) {
        guard HKHealthStore.isHealthDataAvailable() else { call.resolve(["asked": false]); return }
        store.requestAuthorization(toShare: [], read: [stepType]) { ok, _ in
            call.resolve(["asked": ok])
        }
    }

    @objc func todaySteps(_ call: CAPPluginCall) {
        guard HKHealthStore.isHealthDataAvailable() else { call.resolve(["steps": 0]); return }
        let start = Calendar.current.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(withStart: start, end: Date(), options: .strictStartDate)
        let q = HKStatisticsQuery(quantityType: stepType, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, stats, _ in
            let steps = stats?.sumQuantity()?.doubleValue(for: .count()) ?? 0
            call.resolve(["steps": Int(steps)])
        }
        store.execute(q)
    }
}
