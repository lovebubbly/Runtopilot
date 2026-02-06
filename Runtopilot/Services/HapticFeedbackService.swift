import UIKit

/// 코칭 액션에 따른 햅틱 피드백
struct HapticFeedbackService {
    static func play(for type: HapticType) {
        switch type {
        case .increase:
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred()
        case .decrease:
            let generator = UIImpactFeedbackGenerator(style: .light)
            generator.impactOccurred()
        case .success:
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
        }
    }
}
