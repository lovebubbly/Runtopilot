import Foundation

/// 애플워치에서 수집한 심박수 데이터
struct HeartRateData: Codable, Identifiable {
    let id: UUID
    let bpm: Double
    let timestamp: Date

    init(bpm: Double, timestamp: Date = .now) {
        self.id = UUID()
        self.bpm = bpm
        self.timestamp = timestamp
    }

    /// WatchConnectivity 전송용 딕셔너리 변환
    var asDictionary: [String: Any] {
        [
            "bpm": bpm,
            "timestamp": timestamp.timeIntervalSince1970
        ]
    }

    init?(from dictionary: [String: Any]) {
        guard let bpm = dictionary["bpm"] as? Double,
              let timestamp = dictionary["timestamp"] as? TimeInterval else {
            return nil
        }
        self.id = UUID()
        self.bpm = bpm
        self.timestamp = Date(timeIntervalSince1970: timestamp)
    }
}
