import Foundation
import Combine

/// 코칭 세션 전체를 관리하는 ViewModel
@MainActor
final class CoachingViewModel: ObservableObject {
    // MARK: - Published State

    @Published var currentHeartRate: Double?
    @Published var latestRecommendation: CoachingRecommendation?
    @Published var currentPhase: WorkoutPhase?
    @Published var isSessionActive = false
    @Published var isInRunnerHighZone = false
    @Published var timeInZone: TimeInterval = 0
    @Published var runnerHighProgress: Double = 0  // 0.0 ~ 1.0
    @Published var elapsedTimeString = "00:00"
    @Published var sessionHistory: [SessionSummary] = []

    // MARK: - Internal

    private(set) var profile: RunnerProfile = .load()
    private var coach: RunnerHighCoach?
    private var sessionStart: Date?
    private var timer: Timer?
    private var heartRateBuffer: [HeartRateData] = []
    private var runnerHighZoneEntryTime: Date?

    /// 러너스하이 달성에 필요한 존 유지 시간 (20분)
    private let runnerHighThreshold: TimeInterval = 1200

    var currentZoneDisplay: String {
        guard let hr = currentHeartRate else { return "" }
        let calc = HeartRateZoneCalculator(profile: profile)
        return calc.zone(for: hr).displayName
    }

    var targetHRRange: ClosedRange<Double>? {
        guard isSessionActive else { return nil }
        let calc = HeartRateZoneCalculator(profile: profile)
        return calc.runnerHighRange
    }

    var runnerHighStatusMessage: String {
        if !isSessionActive {
            return "러닝을 시작하면 러너스하이 게이지가 채워져요"
        }
        if isInRunnerHighZone {
            let remaining = max(0, runnerHighThreshold - timeInZone)
            if remaining <= 0 {
                return "러너스하이 달성! 이 느낌을 즐기세요"
            }
            return "러너스하이까지 약 \(Int(remaining / 60))분 남았어요"
        }
        return "심박수를 목표 존까지 올려보세요"
    }

    // MARK: - Session Control

    func startSession() {
        profile = .load()
        coach = RunnerHighCoach(profile: profile)
        coach?.startSession()
        sessionStart = .now
        isSessionActive = true
        heartRateBuffer = []
        runnerHighZoneEntryTime = nil
        timeInZone = 0
        runnerHighProgress = 0

        // 1초 타이머: 경과 시간 업데이트
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.updateTimer()
            }
        }
    }

    func stopSession() {
        timer?.invalidate()
        timer = nil
        isSessionActive = false

        // 세션 기록 저장
        if let start = sessionStart {
            let duration = Date.now.timeIntervalSince(start)
            let avgHR = heartRateBuffer.isEmpty ? 0 :
                heartRateBuffer.map(\.bpm).reduce(0, +) / Double(heartRateBuffer.count)
            let maxHR = heartRateBuffer.map(\.bpm).max() ?? 0

            let summary = SessionSummary(
                duration: duration,
                averageHeartRate: avgHR,
                maxHeartRate: maxHR,
                timeInRunnerHighZone: timeInZone
            )
            sessionHistory.insert(summary, at: 0)
        }

        currentPhase = nil
        latestRecommendation = nil
    }

    // MARK: - Heart Rate Processing

    func handleHeartRate(_ data: HeartRateData) {
        guard isSessionActive, let coach else { return }

        currentHeartRate = data.bpm
        heartRateBuffer.append(data)

        let recommendation = coach.processHeartRate(data)
        latestRecommendation = recommendation
        currentPhase = recommendation.currentPhase

        // 러너스하이 존 추적
        let calc = HeartRateZoneCalculator(profile: profile)
        let inZone = calc.isInRunnerHighZone(data.bpm)

        if inZone && !isInRunnerHighZone {
            runnerHighZoneEntryTime = .now
        } else if !inZone {
            runnerHighZoneEntryTime = nil
        }
        isInRunnerHighZone = inZone

        if let entry = runnerHighZoneEntryTime {
            timeInZone = Date.now.timeIntervalSince(entry)
            runnerHighProgress = min(timeInZone / runnerHighThreshold, 1.0)
        } else {
            // 존 밖이면 서서히 게이지 감소
            runnerHighProgress = max(runnerHighProgress - 0.01, 0)
        }
    }

    // MARK: - Private

    private func updateTimer() {
        guard let start = sessionStart else { return }
        let elapsed = Date.now.timeIntervalSince(start)
        let minutes = Int(elapsed) / 60
        let seconds = Int(elapsed) % 60
        elapsedTimeString = String(format: "%02d:%02d", minutes, seconds)
    }
}
