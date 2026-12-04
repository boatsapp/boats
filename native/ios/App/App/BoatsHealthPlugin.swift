// BOATS — Apple Health, the parts the shared @capgo/capacitor-health plugin doesn't do:
// one permission sheet for everything BOATS uses, reading the latest body weight, and saving a finished
// workout (with its calories) to Apple Health. Steps are still read through @capgo/capacitor-health.
// Target membership: App only. Needs the HealthKit capability, NSHealthShareUsageDescription and
// NSHealthUpdateUsageDescription.
//
// JavaScript (window.Capacitor.Plugins.BoatsHealth):
//   requestAccess()                        -> { asked }   read: steps, body weight, heart rate, active calories · write: workouts, active calories
//   latestWeight()                         -> { kg, at } or {}   (at = ms since 1970)
//   saveWorkout({ id, start, end, kcal })  -> { saved, reason? }   start/end in ms; id prevents duplicates

import Foundation
import Capacitor
import HealthKit

@objc(BoatsHealthPlugin)
public class BoatsHealthPlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "BoatsHealthPlugin"
    public let jsName = "BoatsHealth"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "requestAccess", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "latestWeight", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "saveWorkout", returnType: CAPPluginReturnPromise),
    ]

    private let store = HKHealthStore()
    private var readTypes: Set<HKObjectType> { [HKQuantityType(.stepCount), HKQuantityType(.bodyMass), HKQuantityType(.heartRate), HKQuantityType(.activeEnergyBurned)] }   // heart rate + active calories: from a watch/ring during a workout (v326)
    private var shareTypes: Set<HKSampleType> { [HKObjectType.workoutType(), HKQuantityType(.activeEnergyBurned)] }

    @objc func requestAccess(_ call: CAPPluginCall) {
        guard HKHealthStore.isHealthDataAvailable() else { call.resolve(["asked": false]); return }
        store.requestAuthorization(toShare: shareTypes, read: readTypes) { ok, _ in call.resolve(["asked": ok]) }
    }

    @objc func latestWeight(_ call: CAPPluginCall) {
        guard HKHealthStore.isHealthDataAvailable() else { call.resolve([:]); return }
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
        let q = HKSampleQuery(sampleType: HKQuantityType(.bodyMass), predicate: nil, limit: 1, sortDescriptors: [sort]) { _, samples, _ in
            guard let s = samples?.first as? HKQuantitySample else { call.resolve([:]); return }
            call.resolve(["kg": s.quantity.doubleValue(for: .gramUnit(with: .kilo)),
                          "at": s.endDate.timeIntervalSince1970 * 1000])
        }
        store.execute(q)
    }

    @objc func saveWorkout(_ call: CAPPluginCall) {
        guard HKHealthStore.isHealthDataAvailable(),
              let startMs = call.getDouble("start"), let endMs = call.getDouble("end"), endMs > startMs else {
            call.resolve(["saved": false, "reason": "bad-input"]); return
        }
        guard store.authorizationStatus(for: HKObjectType.workoutType()) == .sharingAuthorized else {
            call.resolve(["saved": false, "reason": "not-allowed"]); return
        }
        let start = Date(timeIntervalSince1970: startMs / 1000), end = Date(timeIntervalSince1970: endMs / 1000)
        let kcal = call.getDouble("kcal") ?? 0
        let id = call.getString("id") ?? UUID().uuidString

        Task {
            do {
                // Already saved this workout (same BOATS id)? Don't add it twice.
                if try await self.alreadySaved(id: id) { call.resolve(["saved": false, "reason": "duplicate"]); return }
                let config = HKWorkoutConfiguration()
                config.activityType = .traditionalStrengthTraining
                config.locationType = .indoor
                let builder = HKWorkoutBuilder(healthStore: self.store, configuration: config, device: .local())
                try await builder.beginCollection(at: start)
                if kcal > 0, self.store.authorizationStatus(for: HKQuantityType(.activeEnergyBurned)) == .sharingAuthorized {
                    let sample = HKQuantitySample(type: HKQuantityType(.activeEnergyBurned),
                                                  quantity: HKQuantity(unit: .kilocalorie(), doubleValue: kcal),
                                                  start: start, end: end)
                    try await builder.addSamples([sample])
                }
                try await builder.addMetadata([HKMetadataKeyExternalUUID: id])
                try await builder.endCollection(at: end)
                let workout = try await builder.finishWorkout()
                call.resolve(["saved": workout != nil])
            } catch {
                call.resolve(["saved": false, "reason": error.localizedDescription])
            }
        }
    }

    private func alreadySaved(id: String) async throws -> Bool {
        let predicate = HKQuery.predicateForObjects(withMetadataKey: HKMetadataKeyExternalUUID, allowedValues: [id])
        return try await withCheckedThrowingContinuation { cont in
            let q = HKSampleQuery(sampleType: HKObjectType.workoutType(), predicate: predicate, limit: 1, sortDescriptors: nil) { _, samples, error in
                if let error { cont.resume(throwing: error) } else { cont.resume(returning: !(samples ?? []).isEmpty) }
            }
            self.store.execute(q)
        }
    }
}
