import Foundation

/// 러너스하이 유도를 위한 운동 페이즈
enum WorkoutPhase: String, Codable, CaseIterable {
    case warmUp       // 0~5분: 워밍업, Zone 1-2로 진입
    case buildUp      // 5~15분: 점진적으로 Zone 3까지 올림
    case sustainHigh  // 15~40분: Zone 3-4 유지 → 러너스하이 유도
    case coolDown     // 40분~: 쿨다운

    var displayName: String {
        switch self {
        case .warmUp: return "워밍업"
        case .buildUp: return "빌드업"
        case .sustainHigh: return "러너스하이 존"
        case .coolDown: return "쿨다운"
        }
    }

    var description: String {
        switch self {
        case .warmUp:
            return "몸을 천천히 깨우는 중"
        case .buildUp:
            return "심박수를 목표 존까지 올리는 중"
        case .sustainHigh:
            return "러너스하이 존 유지! 이 느낌을 즐기세요"
        case .coolDown:
            return "수고했어요. 천천히 마무리합니다"
        }
    }

    /// 각 페이즈의 목표 심박수 존 (최대심박수 대비 %)
    var targetHRRange: ClosedRange<Double> {
        switch self {
        case .warmUp:      return 0.50...0.65
        case .buildUp:     return 0.65...0.75
        case .sustainHigh: return 0.70...0.85
        case .coolDown:    return 0.50...0.65
        }
    }

    /// 경과 시간(초) 기반으로 현재 페이즈 결정
    static func phase(forElapsedSeconds seconds: TimeInterval) -> WorkoutPhase {
        switch seconds {
        case ..<300:       return .warmUp       // 0~5분
        case ..<900:       return .buildUp      // 5~15분
        case ..<2400:      return .sustainHigh  // 15~40분
        default:           return .coolDown     // 40분~
        }
    }
}
