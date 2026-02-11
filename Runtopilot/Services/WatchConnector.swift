import Foundation
import WatchConnectivity

/// iPhone ↔ Apple Watch 통신 관리 (iPhone 측)
final class WatchConnector: NSObject, ObservableObject {
    @Published var isConnected = false
    @Published var isReachable = false

    /// 심박수 수신 콜백
    var onHeartRateReceived: ((HeartRateData) -> Void)?

    private var session: WCSession?

    override init() {
        super.init()
        if WCSession.isSupported() {
            session = WCSession.default
            session?.delegate = self
            session?.activate()
        }
    }

    /// Watch에 코칭 추천 전송
    func sendRecommendation(_ recommendation: CoachingRecommendation) {
        guard let session, session.isReachable else { return }

        let message: [String: Any] = [
            "type": "coaching",
            "speed": recommendation.recommendedSpeed,
            "incline": recommendation.recommendedIncline,
            "action": recommendation.action.rawValue,
            "message": recommendation.message,
            "phase": recommendation.currentPhase.rawValue
        ]

        session.sendMessage(message, replyHandler: nil)
    }

    /// Watch에 세션 시작/종료 명령 전송
    func sendSessionCommand(_ command: String) {
        guard let session, session.isReachable else { return }
        session.sendMessage(["type": "command", "command": command], replyHandler: nil)
    }
}

// MARK: - WCSessionDelegate

extension WatchConnector: WCSessionDelegate {
    func session(
        _ session: WCSession,
        activationDidCompleteWith activationState: WCSessionActivationState,
        error: Error?
    ) {
        DispatchQueue.main.async {
            self.isConnected = activationState == .activated
        }
    }

    func sessionDidBecomeInactive(_ session: WCSession) {
        DispatchQueue.main.async {
            self.isConnected = false
        }
    }

    func sessionDidDeactivate(_ session: WCSession) {
        DispatchQueue.main.async {
            self.isConnected = false
        }
        // 재활성화
        session.activate()
    }

    func sessionReachabilityDidChange(_ session: WCSession) {
        DispatchQueue.main.async {
            self.isReachable = session.isReachable
        }
    }

    /// Watch에서 심박수 메시지 수신
    func session(
        _ session: WCSession,
        didReceiveMessage message: [String: Any]
    ) {
        guard let type = message["type"] as? String else { return }

        switch type {
        case "heartRate":
            if let data = HeartRateData(from: message) {
                DispatchQueue.main.async {
                    self.onHeartRateReceived?(data)
                }
            }
        default:
            break
        }
    }
}
