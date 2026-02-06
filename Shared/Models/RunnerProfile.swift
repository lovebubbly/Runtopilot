import Foundation

/// 러너 프로필 (심박수 존 계산의 기반)
struct RunnerProfile: Codable {
    var age: Int
    var restingHeartRate: Double
    var fitnessLevel: FitnessLevel
    var preferredUnit: SpeedUnit

    /// 최대심박수 (Tanaka 공식: 208 - 0.7 * age)
    var maxHeartRate: Double {
        208.0 - 0.7 * Double(age)
    }

    /// 심박수 여유량 (HRR = maxHR - restingHR), Karvonen 공식용
    var heartRateReserve: Double {
        maxHeartRate - restingHeartRate
    }

    /// Karvonen 공식으로 목표 심박수 계산
    /// targetPercent: 0.0~1.0 (최대심박수 대비 비율)
    func targetHeartRate(at percent: Double) -> Double {
        restingHeartRate + (heartRateReserve * percent)
    }

    /// 기본 프로필
    static let `default` = RunnerProfile(
        age: 30,
        restingHeartRate: 65,
        fitnessLevel: .intermediate,
        preferredUnit: .kmh
    )

    /// UserDefaults 저장/로드 키
    private static let storageKey = "runner_profile"

    func save() {
        if let data = try? JSONEncoder().encode(self) {
            UserDefaults.standard.set(data, forKey: Self.storageKey)
        }
    }

    static func load() -> RunnerProfile {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let profile = try? JSONDecoder().decode(RunnerProfile.self, from: data) else {
            return .default
        }
        return profile
    }
}

enum FitnessLevel: String, Codable, CaseIterable {
    case beginner
    case intermediate
    case advanced

    var displayName: String {
        switch self {
        case .beginner:     return "초급"
        case .intermediate: return "중급"
        case .advanced:     return "상급"
        }
    }

    /// 기본 트레드밀 속도 (km/h)
    var baseSpeed: Double {
        switch self {
        case .beginner:     return 6.0
        case .intermediate: return 8.0
        case .advanced:     return 10.0
        }
    }

    /// 최대 트레드밀 속도 (km/h)
    var maxSpeed: Double {
        switch self {
        case .beginner:     return 10.0
        case .intermediate: return 13.0
        case .advanced:     return 16.0
        }
    }

    /// 최대 인클라인 (%)
    var maxIncline: Double {
        switch self {
        case .beginner:     return 5.0
        case .intermediate: return 8.0
        case .advanced:     return 12.0
        }
    }
}

enum SpeedUnit: String, Codable, CaseIterable {
    case kmh
    case mph

    var displayName: String {
        switch self {
        case .kmh: return "km/h"
        case .mph: return "mph"
        }
    }

    func convert(_ kmh: Double) -> Double {
        switch self {
        case .kmh: return kmh
        case .mph: return kmh * 0.621371
        }
    }
}
