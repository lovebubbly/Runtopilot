import SwiftUI

struct SessionHistoryView: View {
    @EnvironmentObject var coachingVM: CoachingViewModel

    var body: some View {
        NavigationStack {
            if coachingVM.sessionHistory.isEmpty {
                ContentUnavailableView(
                    "아직 기록이 없어요",
                    systemImage: "chart.bar",
                    description: Text("러닝을 완료하면 여기에 기록이 쌓여요")
                )
            } else {
                List(coachingVM.sessionHistory) { session in
                    SessionRow(session: session)
                }
            }
        }
        .navigationTitle("러닝 기록")
    }
}

struct SessionRow: View {
    let session: SessionSummary

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(session.date, style: .date)
                    .font(.headline)
                Spacer()
                Text(formatDuration(session.duration))
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 16) {
                Label("\(Int(session.averageHeartRate)) BPM", systemImage: "heart.fill")
                    .font(.caption)
                    .foregroundStyle(.red)

                Label(
                    "\(Int(session.timeInRunnerHighZone / 60))분",
                    systemImage: "flame.fill"
                )
                .font(.caption)
                .foregroundStyle(.orange)

                if session.achievedRunnerHigh {
                    Text("Runner's High!")
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(.orange, in: Capsule())
                }
            }
        }
        .padding(.vertical, 4)
    }

    private func formatDuration(_ seconds: TimeInterval) -> String {
        let m = Int(seconds) / 60
        let s = Int(seconds) % 60
        return String(format: "%d:%02d", m, s)
    }
}

/// 세션 요약 데이터
struct SessionSummary: Identifiable, Codable {
    let id: UUID
    let date: Date
    let duration: TimeInterval
    let averageHeartRate: Double
    let maxHeartRate: Double
    let timeInRunnerHighZone: TimeInterval
    let achievedRunnerHigh: Bool

    init(
        date: Date = .now,
        duration: TimeInterval,
        averageHeartRate: Double,
        maxHeartRate: Double,
        timeInRunnerHighZone: TimeInterval
    ) {
        self.id = UUID()
        self.date = date
        self.duration = duration
        self.averageHeartRate = averageHeartRate
        self.maxHeartRate = maxHeartRate
        self.timeInRunnerHighZone = timeInRunnerHighZone
        // 러너스하이 존에서 20분 이상 유지했으면 달성
        self.achievedRunnerHigh = timeInRunnerHighZone >= 1200
    }
}
