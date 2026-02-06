import Foundation
import WatchConnectivity

/// Apple Watch → iPhone 통신 관리 (Watch 측)
final class PhoneConnector: NSObject, ObservableObject {
    @Published var isPhoneReachable = false

    /// 코칭 추천 수신 콜백 (speed, incline, message)
    var onCoachingReceived: ((Double, Double, String) -> Void)?

    private var session: WCSession?

    override init() {
        super.init()
        if WCSession.isSupported() {
            session = WCSession.default
            session?.delegate = self
            session?.activate()
        }
    }

    /// 심박수 데이터를 iPhone으로 전송
    func sendHeartRate(_ data: HeartRateData) {
        guard let session, session.isReachable else { return }

        var message = data.asDictionary
        message["type"] = "heartRate"

        session.sendMessage(message, replyHandler: nil) { error in
            print("심박수 전송 실패: \(error)")
        }
    }
}

// MARK: - WCSessionDelegate

extension PhoneConnector: WCSessionDelegate {
    func session(
        _ session: WCSession,
        activationDidCompleteWith activationState: WCSessionActivationState,
        error: Error?
    ) {
        DispatchQueue.main.async {
            self.isPhoneReachable = session.isReachable
        }
    }

    func sessionReachabilityDidChange(_ session: WCSession) {
        DispatchQueue.main.async {
            self.isPhoneReachable = session.isReachable
        }
    }

    /// iPhone에서 코칭 메시지 수신
    func session(
        _ session: WCSession,
        didReceiveMessage message: [String: Any]
    ) {
        guard let type = message["type"] as? String else { return }

        switch type {
        case "coaching":
            let speed = message["speed"] as? Double ?? 0
            let incline = message["incline"] as? Double ?? 0
            let msg = message["message"] as? String ?? ""

            DispatchQueue.main.async {
                self.onCoachingReceived?(speed, incline, msg)
            }

        case "command":
            if let command = message["command"] as? String {
                print("수신된 명령: \(command)")
            }

        default:
            break
        }
    }
}
