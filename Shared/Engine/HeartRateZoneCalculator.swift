import Foundation

/// 심박수 존 계산기
struct HeartRateZoneCalculator {
    let profile: RunnerProfile

    /// 5-Zone 심박수 모델
    enum Zone: Int, CaseIterable, Comparable {
        case zone1 = 1  // 50-60% — 회복
        case zone2 = 2  // 60-70% — 지방 연소
        case zone3 = 3  // 70-80% — 유산소 (러너스하이 시작)
        case zone4 = 4  // 80-90% — 역치 (러너스하이 최적)
        case zone5 = 5  // 90-100% — VO2max (과부하)

        static func < (lhs: Zone, rhs: Zone) -> Bool {
            lhs.rawValue < rhs.rawValue
        }

        var displayName: String {
            switch self {
            case .zone1: return "Zone 1 · 회복"
            case .zone2: return "Zone 2 · 지방연소"
            case .zone3: return "Zone 3 · 유산소"
            case .zone4: return "Zone 4 · 역치"
            case .zone5: return "Zone 5 · VO2max"
            }
        }

        var color: ZoneColor {
            switch self {
            case .zone1: return .blue
            case .zone2: return .green
            case .zone3: return .yellow
            case .zone4: return .orange
            case .zone5: return .red
            }
        }

        /// 러너스하이에 최적인 존인지
        var isRunnerHighZone: Bool {
            self == .zone3 || self == .zone4
        }
    }

    enum ZoneColor: String {
        case blue, green, yellow, orange, red
    }

    /// 현재 심박수의 존 판별
    func zone(for heartRate: Double) -> Zone {
        let percent = heartRatePercent(heartRate)
        switch percent {
        case ..<0.60: return .zone1
        case ..<0.70: return .zone2
        case ..<0.80: return .zone3
        case ..<0.90: return .zone4
        default:      return .zone5
        }
    }

    /// 현재 심박수가 최대심박수의 몇 %인지
    func heartRatePercent(_ heartRate: Double) -> Double {
        heartRate / profile.maxHeartRate
    }

    /// 특정 존의 심박수 범위
    func heartRateRange(for zone: Zone) -> ClosedRange<Double> {
        let lower: Double
        let upper: Double
        switch zone {
        case .zone1: lower = 0.50; upper = 0.60
        case .zone2: lower = 0.60; upper = 0.70
        case .zone3: lower = 0.70; upper = 0.80
        case .zone4: lower = 0.80; upper = 0.90
        case .zone5: lower = 0.90; upper = 1.00
        }
        return (profile.maxHeartRate * lower)...(profile.maxHeartRate * upper)
    }

    /// 러너스하이 존 심박수 범위
    var runnerHighRange: ClosedRange<Double> {
        let lower = profile.maxHeartRate * 0.70
        let upper = profile.maxHeartRate * 0.85
        return lower...upper
    }

    /// 현재 심박수가 러너스하이 존에 있는지
    func isInRunnerHighZone(_ heartRate: Double) -> Bool {
        runnerHighRange.contains(heartRate)
    }

    /// 러너스하이 존까지 필요한 심박수 차이 (음수면 이미 도달/초과)
    func distanceToRunnerHighZone(_ heartRate: Double) -> Double {
        if heartRate < runnerHighRange.lowerBound {
            return runnerHighRange.lowerBound - heartRate
        } else if heartRate > runnerHighRange.upperBound {
            return heartRate - runnerHighRange.upperBound
        }
        return 0
    }
}
