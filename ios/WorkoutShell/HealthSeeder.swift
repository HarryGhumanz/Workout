#if DEBUG
import Foundation
import HealthKit

/// Test builds only: fills the Simulator's Health store with sample data
/// so the shell can be tried without a Watch. Runs only when the app is
/// launched with the `-seedHealth` argument, and is not compiled into
/// release builds at all.
enum HealthSeeder {
    static let writeTypes: Set<HKSampleType> = [
        HKObjectType.workoutType(),
        HKQuantityType(.heartRate), HKQuantityType(.stepCount), HKQuantityType(.activeEnergyBurned),
        HKQuantityType(.bodyMass), HKQuantityType(.distanceWalkingRunning),
        HKQuantityType(.restingHeartRate),
    ]

    private static var liveTimer: Timer?
    private static let bpm = HKUnit.count().unitDivided(by: .minute())

    static func seed(store: HKHealthStore, done: @escaping () -> Void) {
        // Add the sample data once per install, so relaunching does not
        // pile up copies; the fake live heart rate still runs each time.
        if UserDefaults.standard.bool(forKey: "healthSeeded") {
            startLiveHeartRate(store: store)
            return done()
        }
        UserDefaults.standard.set(true, forKey: "healthSeeded")
        let now = Date()
        let cal = Calendar.current
        let today = cal.startOfDay(for: now)
        var samples: [HKSample] = []

        // Today's activity, spread over the morning. (Exercise minutes
        // are written by Apple only, so they stay 0 in the Simulator.)
        for h in 0..<6 {
            let s = today.addingTimeInterval(Double(7 + h) * 3600)
            guard s < now else { break }
            let e = min(s.addingTimeInterval(3000), now)
            samples.append(HKQuantitySample(type: HKQuantityType(.stepCount), quantity: HKQuantity(unit: .count(), doubleValue: 900), start: s, end: e))
            samples.append(HKQuantitySample(type: HKQuantityType(.activeEnergyBurned), quantity: HKQuantity(unit: .kilocalorie(), doubleValue: 45), start: s, end: e))
        }
        samples.append(HKQuantitySample(type: HKQuantityType(.restingHeartRate), quantity: HKQuantity(unit: bpm, doubleValue: 58), start: today, end: today))
        // Weight over the past weeks.
        for (i, kg) in [82.4, 81.9, 81.6, 81.1].enumerated() {
            let d = cal.date(byAdding: .day, value: -21 + i * 7, to: now)!
            samples.append(HKQuantitySample(type: HKQuantityType(.bodyMass), quantity: HKQuantity(unit: .gramUnit(with: .kilo), doubleValue: kg), start: d, end: d))
        }

        store.save(samples) { _, _ in
            let plans: [(HKWorkoutActivityType, Int, Int, Double, Double)] = [
                // type, days ago, minutes, kcal, avg HR
                (.running, 1, 32, 340, 152),
                (.traditionalStrengthTraining, 2, 55, 280, 118),
                (.walking, 4, 45, 190, 104),
                (.highIntensityIntervalTraining, 6, 25, 260, 158),
            ]
            let group = DispatchGroup()
            for p in plans {
                group.enter()
                let start = cal.date(byAdding: .day, value: -p.1, to: cal.date(bySettingHour: 18, minute: 0, second: 0, of: now)!)!
                addWorkout(store: store, type: p.0, start: start, minutes: p.2, kcal: p.3, avgHR: p.4) { group.leave() }
            }
            group.notify(queue: .main) {
                startLiveHeartRate(store: store)
                done()
            }
        }
    }

    private static func addWorkout(store: HKHealthStore, type: HKWorkoutActivityType, start: Date, minutes: Int,
                                   kcal: Double, avgHR: Double, done: @escaping () -> Void) {
        let config = HKWorkoutConfiguration()
        config.activityType = type
        let builder = HKWorkoutBuilder(healthStore: store, configuration: config, device: nil)
        let end = start.addingTimeInterval(Double(minutes) * 60)
        builder.beginCollection(withStart: start) { _, _ in
            var s: [HKSample] = [HKQuantitySample(type: HKQuantityType(.activeEnergyBurned),
                                                  quantity: HKQuantity(unit: .kilocalorie(), doubleValue: kcal), start: start, end: end)]
            if type == .running || type == .walking {
                let km = type == .running ? 5.2 : 3.6
                s.append(HKQuantitySample(type: HKQuantityType(.distanceWalkingRunning),
                                          quantity: HKQuantity(unit: .meterUnit(with: .kilo), doubleValue: km), start: start, end: end))
            }
            for i in 0..<minutes {
                let t = start.addingTimeInterval(Double(i) * 60 + 30)
                let v = avgHR + Double((i % 7) - 3) * 3
                s.append(HKQuantitySample(type: HKQuantityType(.heartRate), quantity: HKQuantity(unit: bpm, doubleValue: v), start: t, end: t))
            }
            builder.add(s) { _, _ in
                builder.endCollection(withEnd: end) { _, _ in
                    builder.finishWorkout { _, _ in done() }
                }
            }
        }
    }

    /// A fake Watch: one heart-rate sample every 5 seconds while the app runs.
    private static func startLiveHeartRate(store: HKHealthStore) {
        liveTimer?.invalidate()
        var n = 0
        liveTimer = Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { _ in
            n += 1
            let v = 112 + Double((n * 7) % 23)
            let t = Date()
            store.save(HKQuantitySample(type: HKQuantityType(.heartRate), quantity: HKQuantity(unit: bpm, doubleValue: v), start: t, end: t)) { _, _ in }
        }
    }
}
#endif
