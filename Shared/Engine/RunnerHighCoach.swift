import Foundation

/// 러너스하이 유도 코칭 엔진
///
/// 심박수 데이터를 기반으로 트레드밀 속도와 인클라인을 실시간 추천한다.
/// 목표: 심박수를 Zone 3-4 (70-85% maxHR)에 안정적으로 유지하여
/// 엔도르핀/엔도카나비노이드 분비를 극대화하는 것.
final class RunnerHighCoach {
    private let profile: RunnerProfile
    private let zoneCalculator: HeartRateZoneCalculator

    private var currentSpeed: Double      // km/h
    private var currentIncline: Double    // %
    private var heartRateHistory: [HeartRateData] = []
    private var sessionStartTime: Date?
    private var runnerHighStartTime: Date? // 러너스하이 존 진입 시각
    private var consecutiveInZoneCount: Int = 0

    /// 속도/인클라인 조절 스텝
    private let speedStep: Double = 0.5     // km/h
    private let inclineStep: Double = 0.5   // %

    /// 추천 생성 쿨다운 (너무 자주 바뀌지 않도록)
    private var lastRecommendationTime: Date?
    private let minimumRecommendationInterval: TimeInterval = 15 // 15초

    init(profile: RunnerProfile) {
        self.profile = profile
        self.zoneCalculator = HeartRateZoneCalculator(profile: profile)
        self.currentSpeed = profile.fitnessLevel.baseSpeed
        self.currentIncline = 1.0
    }

    /// 세션 시작
    func startSession() {
        sessionStartTime = .now
        heartRateHistory = []
        runnerHighStartTime = nil
        consecutiveInZoneCount = 0
        currentSpeed = profile.fitnessLevel.baseSpeed
        currentIncline = 1.0
    }

    /// 새로운 심박수 데이터 수신 → 코칭 추천 생성
    func processHeartRate(_ data: HeartRateData) -> CoachingRecommendation {
        heartRateHistory.append(data)

        let elapsed = elapsedSeconds
        let phase = WorkoutPhase.phase(forElapsedSeconds: elapsed)
        let zone = zoneCalculator.zone(for: data.bpm)
        let isInRunnerHigh = zoneCalculator.isInRunnerHighZone(data.bpm)

        // 러너스하이 존 체류 시간 추적
        if isInRunnerHigh {
            consecutiveInZoneCount += 1
            if runnerHighStartTime == nil {
                runnerHighStartTime = data.timestamp
            }
        } else {
            consecutiveInZoneCount = 0
            runnerHighStartTime = nil
        }

        let recommendation = generateRecommendation(
            heartRate: data.bpm,
            zone: zone,
            phase: phase,
            isInRunnerHigh: isInRunnerHigh
        )

        currentSpeed = recommendation.recommendedSpeed
        currentIncline = recommendation.recommendedIncline
        lastRecommendationTime = .now

        return recommendation
    }

    // MARK: - Private

    private var elapsedSeconds: TimeInterval {
        guard let start = sessionStartTime else { return 0 }
        return Date.now.timeIntervalSince(start)
    }

    /// 러너스하이 존 체류 시간 (초)
    var timeInRunnerHighZone: TimeInterval {
        guard let start = runnerHighStartTime else { return 0 }
        return Date.now.timeIntervalSince(start)
    }

    /// 최근 N개 심박수 평균
    private func recentAverageHR(count: Int = 5) -> Double {
        let recent = heartRateHistory.suffix(count)
        guard !recent.isEmpty else { return 0 }
        return recent.map(\.bpm).reduce(0, +) / Double(recent.count)
    }

    /// 심박수 추세 (양수: 상승, 음수: 하강)
    private func heartRateTrend() -> Double {
        guard heartRateHistory.count >= 3 else { return 0 }
        let recent = Array(heartRateHistory.suffix(5))
        guard recent.count >= 2 else { return 0 }
        let first = recent.prefix(recent.count / 2).map(\.bpm).reduce(0, +)
            / Double(recent.count / 2)
        let second = recent.suffix(recent.count / 2).map(\.bpm).reduce(0, +)
            / Double(recent.count / 2)
        return second - first
    }

    private func generateRecommendation(
        heartRate: Double,
        zone: HeartRateZoneCalculator.Zone,
        phase: WorkoutPhase,
        isInRunnerHigh: Bool
    ) -> CoachingRecommendation {
        var newSpeed = currentSpeed
        var newIncline = currentIncline
        let action: CoachingAction
        let message: String
        let trend = heartRateTrend()
        let targetRange = zoneCalculator.runnerHighRange

        switch phase {
        case .warmUp:
            // 워밍업: 천천히 시작, Zone 2까지만
            if zone >= .zone3 {
                newSpeed = max(newSpeed - speedStep, profile.fitnessLevel.baseSpeed - 2)
                action = .slowDown
                message = "워밍업 중이에요. 좀 더 천천히 달려볼까요?"
            } else {
                action = .maintain
                message = "좋은 페이스! 몸을 깨우는 중이에요 🏃"
            }

        case .buildUp:
            // 빌드업: Zone 3을 향해 점진적으로 올림
            if heartRate < targetRange.lowerBound {
                // 심박수 낮음 → 속도 또는 인클라인 올림
                if trend <= 0 {
                    // 심박수가 오르지 않으면 속도 올림
                    newSpeed = min(newSpeed + speedStep, profile.fitnessLevel.maxSpeed)
                    action = .speedUp
                    message = "심박수를 조금 더 올려볼게요. 속도를 높여주세요!"
                } else {
                    action = .maintain
                    message = "심박수가 올라가는 중이에요. 조금만 더!"
                }
            } else if heartRate > targetRange.upperBound {
                newSpeed = max(newSpeed - speedStep, profile.fitnessLevel.baseSpeed)
                action = .slowDown
                message = "너무 빨라요! 조금 천천히 달려주세요"
            } else {
                action = .maintain
                message = "완벽한 페이스! 이대로 유지하세요"
            }

        case .sustainHigh:
            // 핵심 페이즈: 러너스하이 존 유지
            if isInRunnerHigh {
                if consecutiveInZoneCount > 10 {
                    action = .greatJob
                    let minutes = Int(timeInRunnerHighZone / 60)
                    message = "러너스하이 존 \(minutes)분째! 엔도르핀이 분비되고 있어요 🔥"
                } else {
                    action = .maintain
                    message = "러너스하이 존에 있어요! 이 페이스를 유지하세요"
                }
            } else if heartRate < targetRange.lowerBound {
                // 존 아래: 인클라인 먼저 올리고, 충분하면 속도 올림
                let deficit = targetRange.lowerBound - heartRate
                if deficit > 15 {
                    newSpeed = min(newSpeed + speedStep, profile.fitnessLevel.maxSpeed)
                    action = .speedUp
                    message = "속도를 조금 올려주세요!"
                } else if currentIncline < profile.fitnessLevel.maxIncline {
                    newIncline = min(newIncline + inclineStep, profile.fitnessLevel.maxIncline)
                    action = .increaseIncline
                    message = "인클라인을 살짝 올려서 심박수를 높여볼게요"
                } else {
                    newSpeed = min(newSpeed + speedStep, profile.fitnessLevel.maxSpeed)
                    action = .speedUp
                    message = "속도를 조금 올려주세요!"
                }
            } else {
                // 존 위: 속도/인클라인 내림
                let excess = heartRate - targetRange.upperBound
                if excess > 10 {
                    newSpeed = max(newSpeed - speedStep, profile.fitnessLevel.baseSpeed)
                    newIncline = max(newIncline - inclineStep, 0)
                    action = .slowDown
                    message = "심박수가 너무 높아요! 속도와 인클라인을 낮춰주세요"
                } else if currentIncline > 1.0 {
                    newIncline = max(newIncline - inclineStep, 0)
                    action = .decreaseIncline
                    message = "인클라인을 살짝 낮춰주세요"
                } else {
                    newSpeed = max(newSpeed - speedStep, profile.fitnessLevel.baseSpeed)
                    action = .slowDown
                    message = "조금만 천천히 달려주세요"
                }
            }

        case .coolDown:
            // 쿨다운: 서서히 내림
            if zone > .zone2 {
                newSpeed = max(newSpeed - speedStep, profile.fitnessLevel.baseSpeed - 2)
                newIncline = max(newIncline - inclineStep, 0)
                action = .slowDown
                message = "쿨다운 중이에요. 천천히 줄여가요"
            } else {
                action = .maintain
                message = "좋아요! 호흡을 가다듬어요"
            }
        }

        // 안전 가드: 속도 & 인클라인 범위 제한
        newSpeed = max(3.0, min(newSpeed, profile.fitnessLevel.maxSpeed))
        newIncline = max(0.0, min(newIncline, profile.fitnessLevel.maxIncline))

        return CoachingRecommendation(
            speed: newSpeed,
            incline: newIncline,
            phase: phase,
            action: action,
            message: message
        )
    }
}
