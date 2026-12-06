import Foundation
import HealthKit
import WebKit

/// Reads Health data on the phone and hands it to the web page.
///
/// What the page receives (through `window.__healthReceive`):
/// - `snapshot`: recent workouts (last 90 days), today's activity
///   (steps, active calories, exercise minutes) and the latest weight.
///   Sent when the page loads, whenever the app comes to the front,
///   and every 15 seconds while it is open.
/// - `hr`: the latest heart rate, every few seconds, while the page
///   asks for it (during a session) and the Watch is measuring.
/// - `status`: whether Health is available and permission was asked.
///
/// The data only ever goes from HealthKit into the page's memory.
/// Nothing here writes to a server, and the page does not store it.
final class HealthBridge: NSObject, ObservableObject, WKScriptMessageHandler {
    weak var webView: WKWebView?

    private let store = HKHealthStore()
    private var pageReady = false
    private var authAsked = false
    private var refreshTimer: Timer?
    private var liveHRQuery: HKAnchoredObjectQuery?
    private var wantsLiveHR = false
    private var lastSnapshotJSON: String?

    private static let readTypes: Set<HKObjectType> = {
        var types: Set<HKObjectType> = [HKObjectType.workoutType()]
        let ids: [HKQuantityTypeIdentifier] = [
            .heartRate, .stepCount, .activeEnergyBurned, .appleExerciseTime,
            .bodyMass, .distanceWalkingRunning, .distanceCycling, .restingHeartRate,
        ]
        ids.forEach { types.insert(HKQuantityType($0)) }
        return types
    }()

    // MARK: - App lifecycle

    func appBecameActive() {
        startRefreshTimer()
        refreshAll()
        if wantsLiveHR { startLiveHR() }
    }

    func appWentToBackground() {
        refreshTimer?.invalidate()
        refreshTimer = nil
        stopLiveHR()
    }

    func pageDidLoad() {
        pageReady = true
        if let json = lastSnapshotJSON { send(json) }
        refreshAll()
    }

    // MARK: - Messages from the page

    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let body = message.body as? [String: Any], let type = body["type"] as? String else { return }
        switch type {
        case "ready", "refresh":
            pageReady = true
            if let json = lastSnapshotJSON { send(json) }
            refreshAll()
        case "liveHR":
            wantsLiveHR = (body["on"] as? Bool) ?? false
            if wantsLiveHR { startLiveHR() } else { stopLiveHR() }
        default:
            break
        }
    }

    // MARK: - Permission

    private func ensureAuthorized(_ then: @escaping () -> Void) {
        guard HKHealthStore.isHealthDataAvailable() else {
            sendObject(["type": "status", "available": false])
            return
        }
        if authAsked { then(); return }
        var write: Set<HKSampleType> = []
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-seedHealth") { write = HealthSeeder.writeTypes }
        #endif
        store.requestAuthorization(toShare: write, read: Self.readTypes) { [weak self] _, _ in
            guard let self = self else { return }
            self.authAsked = true
            self.sendObject(["type": "status", "available": true, "asked": true])
            #if DEBUG
            if ProcessInfo.processInfo.arguments.contains("-seedHealth") {
                HealthSeeder.seed(store: self.store) { then() }
                return
            }
            #endif
            then()
        }
    }

    // MARK: - Snapshot

    private func startRefreshTimer() {
        refreshTimer?.invalidate()
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 15, repeats: true) { [weak self] _ in
            self?.refreshAll()
        }
    }

    private func refreshAll() {
        ensureAuthorized { [weak self] in self?.buildSnapshot() }
    }

    private func buildSnapshot() {
        let group = DispatchGroup()
        var workouts: [[String: Any]] = []
        var today: [String: Any] = [:]
        var weight: [String: Any]? = nil

        group.enter()
        fetchWorkouts { workouts = $0; group.leave() }

        let startOfDay = Calendar.current.startOfDay(for: Date())
        let sums: [(String, HKQuantityTypeIdentifier, HKUnit)] = [
            ("steps", .stepCount, .count()),
            ("moveKcal", .activeEnergyBurned, .kilocalorie()),
            ("exerciseMin", .appleExerciseTime, .minute()),
            ("distanceKm", .distanceWalkingRunning, .meterUnit(with: .kilo)),
        ]
        let lock = NSLock()
        for (key, id, unit) in sums {
            group.enter()
            sum(id, unit: unit, from: startOfDay) { value in
                lock.lock(); today[key] = value; lock.unlock()
                group.leave()
            }
        }
        group.enter()
        latest(.restingHeartRate, unit: HKUnit.count().unitDivided(by: .minute())) { value, _ in
            if let value = value { lock.lock(); today["restingHR"] = Int(value.rounded()); lock.unlock() }
            group.leave()
        }
        group.enter()
        latest(.bodyMass, unit: .gramUnit(with: .kilo)) { value, date in
            if let value = value, let date = date {
                weight = ["kg": (value * 10).rounded() / 10, "date": Self.iso(date)]
            }
            group.leave()
        }

        group.notify(queue: .main) { [weak self] in
            var snap: [String: Any] = ["type": "snapshot", "at": Self.iso(Date()), "workouts": workouts, "today": today]
            if let weight = weight { snap["weight"] = weight }
            guard let data = try? JSONSerialization.data(withJSONObject: snap),
                  let json = String(data: data, encoding: .utf8) else { return }
            self?.lastSnapshotJSON = json
            self?.send(json)
        }
    }

    private func fetchWorkouts(_ done: @escaping ([[String: Any]]) -> Void) {
        let since = Calendar.current.date(byAdding: .day, value: -90, to: Date())!
        let predicate = HKQuery.predicateForSamples(withStart: since, end: nil)
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
        let query = HKSampleQuery(sampleType: .workoutType(), predicate: predicate, limit: 150, sortDescriptors: [sort]) { _, samples, _ in
            let list: [[String: Any]] = (samples as? [HKWorkout] ?? []).map { w in
                var item: [String: Any] = [
                    "id": w.uuid.uuidString,
                    "kind": Self.activityName(w.workoutActivityType),
                    "start": Self.iso(w.startDate),
                    "end": Self.iso(w.endDate),
                    "minutes": Int((w.duration / 60).rounded()),
                    "source": w.sourceRevision.source.name,
                ]
                if let kcal = w.statistics(for: HKQuantityType(.activeEnergyBurned))?.sumQuantity()?.doubleValue(for: .kilocalorie()) {
                    item["kcal"] = Int(kcal.rounded())
                }
                let bpm = HKUnit.count().unitDivided(by: .minute())
                if let hr = w.statistics(for: HKQuantityType(.heartRate)) {
                    if let avg = hr.averageQuantity()?.doubleValue(for: bpm) { item["avgHR"] = Int(avg.rounded()) }
                    if let max = hr.maximumQuantity()?.doubleValue(for: bpm) { item["maxHR"] = Int(max.rounded()) }
                }
                let distanceType = w.workoutActivityType == .cycling ? HKQuantityType(.distanceCycling) : HKQuantityType(.distanceWalkingRunning)
                if let km = w.statistics(for: distanceType)?.sumQuantity()?.doubleValue(for: .meterUnit(with: .kilo)), km > 0.05 {
                    item["km"] = (km * 100).rounded() / 100
                }
                return item
            }
            done(list)
        }
        store.execute(query)
    }

    private func sum(_ id: HKQuantityTypeIdentifier, unit: HKUnit, from start: Date, _ done: @escaping (Double) -> Void) {
        let type = HKQuantityType(id)
        let predicate = HKQuery.predicateForSamples(withStart: start, end: nil, options: .strictStartDate)
        let query = HKStatisticsQuery(quantityType: type, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, stats, _ in
            let value = stats?.sumQuantity()?.doubleValue(for: unit) ?? 0
            done(unit == .meterUnit(with: .kilo) ? (value * 100).rounded() / 100 : value.rounded())
        }
        store.execute(query)
    }

    private func latest(_ id: HKQuantityTypeIdentifier, unit: HKUnit, _ done: @escaping (Double?, Date?) -> Void) {
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
        let query = HKSampleQuery(sampleType: HKQuantityType(id), predicate: nil, limit: 1, sortDescriptors: [sort]) { _, samples, _ in
            guard let s = samples?.first as? HKQuantitySample else { return done(nil, nil) }
            done(s.quantity.doubleValue(for: unit), s.endDate)
        }
        store.execute(query)
    }

    // MARK: - Live heart rate

    private func startLiveHR() {
        guard liveHRQuery == nil else { return }
        ensureAuthorized { [weak self] in
            guard let self = self, self.liveHRQuery == nil else { return }
            let since = Date().addingTimeInterval(-120)
            let predicate = HKQuery.predicateForSamples(withStart: since, end: nil)
            let handler: (HKAnchoredObjectQuery, [HKSample]?, [HKDeletedObject]?, HKQueryAnchor?, Error?) -> Void = { [weak self] _, samples, _, _, _ in
                guard let latest = (samples as? [HKQuantitySample])?.max(by: { $0.endDate < $1.endDate }) else { return }
                let bpm = latest.quantity.doubleValue(for: HKUnit.count().unitDivided(by: .minute()))
                self?.sendObject(["type": "hr", "bpm": Int(bpm.rounded()), "at": Self.iso(latest.endDate)])
            }
            let query = HKAnchoredObjectQuery(type: HKQuantityType(.heartRate), predicate: predicate, anchor: nil,
                                              limit: HKObjectQueryNoLimit, resultsHandler: handler)
            query.updateHandler = handler
            self.liveHRQuery = query
            self.store.execute(query)
        }
    }

    private func stopLiveHR() {
        if let q = liveHRQuery { store.stop(q) }
        liveHRQuery = nil
    }

    // MARK: - To the page

    private func sendObject(_ obj: [String: Any]) {
        guard let data = try? JSONSerialization.data(withJSONObject: obj),
              let json = String(data: data, encoding: .utf8) else { return }
        send(json)
    }

    private func send(_ json: String) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self, self.pageReady, let webView = self.webView else { return }
            webView.evaluateJavaScript("window.__healthReceive && window.__healthReceive(\(json));", completionHandler: nil)
        }
    }

    // MARK: - Helpers

    private static let isoFormatter: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime]
        return f
    }()

    static func iso(_ date: Date) -> String { isoFormatter.string(from: date) }

    static func activityName(_ type: HKWorkoutActivityType) -> String {
        switch type {
        case .running: return "Run"
        case .walking: return "Walk"
        case .hiking: return "Hike"
        case .cycling: return "Cycle"
        case .swimming: return "Swim"
        case .rowing: return "Rowing"
        case .elliptical: return "Elliptical"
        case .stairClimbing, .stairs: return "Stairs"
        case .traditionalStrengthTraining: return "Strength"
        case .functionalStrengthTraining: return "Functional strength"
        case .highIntensityIntervalTraining: return "HIIT"
        case .coreTraining: return "Core"
        case .flexibility: return "Flexibility"
        case .cooldown: return "Cooldown"
        case .yoga: return "Yoga"
        case .pilates: return "Pilates"
        case .mixedCardio: return "Cardio"
        case .crossTraining: return "Cross training"
        case .dance, .socialDance, .cardioDance: return "Dance"
        case .boxing, .kickboxing: return "Boxing"
        case .jumpRope: return "Jump rope"
        case .tennis: return "Tennis"
        case .soccer: return "Football"
        case .basketball: return "Basketball"
        default: return "Workout"
        }
    }
}
