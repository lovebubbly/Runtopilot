import Foundation

/// 코칭 엔진이 생성하는 실시간 추천
struct CoachingRecommendation: Codable, Identifiable {
    let id: UUID
    let timestamp: Date
    let recommendedSpeed: Double    // km/h
    let recommendedIncline: Double  // %
    let currentPhase: WorkoutPhase
    let action: CoachingAction
    let message: String

    init(
        speed: Double,
        incline: Double,
        phase: WorkoutPhase,
        action: CoachingAction,
        message: String
    ) {
        self.id = UUID()
        self.timestamp = .now
        self.recommendedSpeed = speed
        self.recommendedIncline = incline
        self.currentPhase = phase
        self.action = action
        self.message = message
    }
}

/// 코칭 액션 유형
enum CoachingAction: String, Codable {
    case speedUp        // 속도 올려
    case slowDown       // 속도 내려
    case increaseIncline // 인클라인 올려
    case decreaseIncline // 인클라인 내려
    case maintain       // 유지해
    case greatJob       // 잘하고 있어!

    var emoji: String {
        switch self {
        case .speedUp:         return "⬆️"
        case .slowDown:        return "⬇️"
        case .increaseIncline: return "⛰️"
        case .decreaseIncline: return "🏔️"
        case .maintain:        return "✅"
        case .greatJob:        return "🔥"
        }
    }

    var hapticType: HapticType {
        switch self {
        case .speedUp, .increaseIncline: return .increase
        case .slowDown, .decreaseIncline: return .decrease
        case .maintain, .greatJob: return .success
        }
    }
}

enum HapticType {
    case increase
    case decrease
    case success
}
