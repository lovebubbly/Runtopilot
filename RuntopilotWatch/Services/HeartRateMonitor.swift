import Foundation
import HealthKit

/// Apple Watch 심박수 모니터링 서비스
@MainActor
final class HeartRateMonitor: NSObject, ObservableObject {
    // MARK: - Published State

    @Published var currentHeartRate: Double = 0
    @Published var isWorkoutActive = false
    @Published var elapsedTimeString = "00:00"
    @Published var recommendedSpeed: Double = 8.0
    @Published var recommendedIncline: Double = 1.0
    @Published var coachingMessage: String?

    // MARK: - Callbacks

    var onHeartRateUpdate: ((Double) -> Void)?

    // MARK: - Private

    private let healthStore = HKHealthStore()
    private var workoutSession: HKWorkoutSession?
    private var workoutBuilder: HKLiveWorkoutBuilder?
    private var timer: Timer?
    private var sessionStart: Date?

    // MARK: - Authorization

    func requestAuthorization() {
        let typesToRead: Set<HKObjectType> = [
            HKObjectType.quantityType(forIdentifier: .heartRate)!,
            HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!,
            HKObjectType.quantityType(forIdentifier: .distanceWalkingRunning)!,
            HKObjectType.workoutType()
        ]

        let typesToWrite: Set<HKSampleType> = [
            HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!,
            HKObjectType.quantityType(forIdentifier: .distanceWalkingRunning)!,
            HKObjectType.workoutType()
        ]

        healthStore.requestAuthorization(toShare: typesToWrite, read: typesToRead) { _, _ in }
    }

    // MARK: - Workout Control

    func startWorkout() {
        requestAuthorization()

        let config = HKWorkoutConfiguration()
        config.activityType = .running
        config.locationType = .indoor

        do {
            workoutSession = try HKWorkoutSession(
                healthStore: healthStore,
                configuration: config
            )
            workoutBuilder = workoutSession?.associatedWorkoutBuilder()

            workoutSession?.delegate = self
            workoutBuilder?.delegate = self
            workoutBuilder?.dataSource = HKLiveWorkoutDataSource(
                healthStore: healthStore,
                workoutConfiguration: config
            )

            let startDate = Date.now
            workoutSession?.startActivity(with: startDate)
            workoutBuilder?.beginCollection(withStart: startDate) { [weak self] _, _ in
                Task { @MainActor [weak self] in
                    self?.isWorkoutActive = true
                    self?.sessionStart = startDate
                    self?.startTimer()
                }
            }
        } catch {
            print("워크아웃 시작 실패: \(error)")
        }
    }

    func stopWorkout() {
        workoutSession?.end()
        isWorkoutActive = false
        timer?.invalidate()
        timer = nil
    }

    // MARK: - Coaching Update (from iPhone)

    func updateCoaching(speed: Double, incline: Double, message: String) {
        recommendedSpeed = speed
        recommendedIncline = incline
        coachingMessage = message
    }

    // MARK: - Private

    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self, let start = self.sessionStart else { return }
                let elapsed = Date.now.timeIntervalSince(start)
                let m = Int(elapsed) / 60
                let s = Int(elapsed) % 60
                self.elapsedTimeString = String(format: "%02d:%02d", m, s)
            }
        }
    }

    private func processHeartRateSamples(_ samples: [HKSample]) {
        guard let quantitySamples = samples as? [HKQuantitySample] else { return }
        guard let sample = quantitySamples.last else { return }

        let bpm = sample.quantity.doubleValue(for: .count().unitDivided(by: .minute()))

        Task { @MainActor in
            self.currentHeartRate = bpm
            self.onHeartRateUpdate?(bpm)
        }
    }
}

// MARK: - HKWorkoutSessionDelegate

extension HeartRateMonitor: HKWorkoutSessionDelegate {
    nonisolated func workoutSession(
        _ workoutSession: HKWorkoutSession,
        didChangeTo toState: HKWorkoutSessionState,
        from fromState: HKWorkoutSessionState,
        date: Date
    ) {
        if toState == .ended {
            Task { @MainActor in
                self.isWorkoutActive = false
            }
            workoutBuilder?.endCollection(withEnd: date) { [weak self] _, _ in
                self?.workoutBuilder?.finishWorkout { _, _ in }
            }
        }
    }

    nonisolated func workoutSession(
        _ workoutSession: HKWorkoutSession,
        didFailWithError error: Error
    ) {
        print("워크아웃 에러: \(error)")
    }
}

// MARK: - HKLiveWorkoutBuilderDelegate

extension HeartRateMonitor: HKLiveWorkoutBuilderDelegate {
    nonisolated func workoutBuilderDidCollectEvent(_ workoutBuilder: HKLiveWorkoutBuilder) {}

    nonisolated func workoutBuilder(
        _ workoutBuilder: HKLiveWorkoutBuilder,
        didCollectDataOf collectedTypes: Set<HKSampleType>
    ) {
        for type in collectedTypes {
            guard let quantityType = type as? HKQuantityType,
                  quantityType == HKQuantityType.quantityType(forIdentifier: .heartRate) else {
                continue
            }

            let statistics = workoutBuilder.statistics(for: quantityType)
            guard let value = statistics?.mostRecentQuantity() else { continue }

            let bpm = value.doubleValue(for: .count().unitDivided(by: .minute()))

            Task { @MainActor in
                self.currentHeartRate = bpm
                self.onHeartRateUpdate?(bpm)
            }
        }
    }
}
