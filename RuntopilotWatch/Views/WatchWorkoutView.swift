import SwiftUI

struct WatchWorkoutView: View {
    @EnvironmentObject var heartRateMonitor: HeartRateMonitor
    @EnvironmentObject var phoneConnector: PhoneConnector

    var body: some View {
        if heartRateMonitor.isWorkoutActive {
            activeWorkoutView
        } else {
            startView
        }
    }

    // MARK: - Start View

    private var startView: some View {
        VStack(spacing: 12) {
            Image(systemName: "figure.run")
                .font(.system(size: 40))
                .foregroundStyle(.orange)

            Text("Runtopilot")
                .font(.headline)

            Button {
                heartRateMonitor.startWorkout()
            } label: {
                HStack {
                    Image(systemName: "play.fill")
                    Text("시작")
                }
            }
            .tint(.orange)
        }
    }

    // MARK: - Active Workout View

    private var activeWorkoutView: some View {
        TabView {
            // 탭 1: 심박수 & 코칭
            mainCoachingTab

            // 탭 2: 속도 & 인클라인 상세
            detailTab

            // 탭 3: 종료 버튼
            controlTab
        }
        .tabViewStyle(.verticalPage)
    }

    private var mainCoachingTab: some View {
        VStack(spacing: 8) {
            // 심박수
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Image(systemName: "heart.fill")
                    .foregroundStyle(.red)
                    .font(.caption)
                Text("\(Int(heartRateMonitor.currentHeartRate))")
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .foregroundStyle(heartRateColor)
            }

            // 코칭 메시지
            if let message = heartRateMonitor.coachingMessage {
                Text(message)
                    .font(.caption2)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            // 경과 시간
            Text(heartRateMonitor.elapsedTimeString)
                .font(.system(.caption, design: .monospaced))
                .foregroundStyle(.secondary)
        }
        .padding()
    }

    private var detailTab: some View {
        VStack(spacing: 12) {
            // 속도
            HStack {
                Image(systemName: "speedometer")
                    .foregroundStyle(.blue)
                VStack(alignment: .leading) {
                    Text("속도")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Text(String(format: "%.1f km/h", heartRateMonitor.recommendedSpeed))
                        .font(.title3.bold())
                }
                Spacer()
            }

            Divider()

            // 인클라인
            HStack {
                Image(systemName: "arrow.up.right")
                    .foregroundStyle(.green)
                VStack(alignment: .leading) {
                    Text("인클라인")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Text(String(format: "%.1f %%", heartRateMonitor.recommendedIncline))
                        .font(.title3.bold())
                }
                Spacer()
            }
        }
        .padding()
    }

    private var controlTab: some View {
        VStack(spacing: 16) {
            Text("운동 종료")
                .font(.headline)

            Button(role: .destructive) {
                heartRateMonitor.stopWorkout()
            } label: {
                Image(systemName: "stop.fill")
                    .font(.title2)
            }
            .tint(.red)
        }
    }

    private var heartRateColor: Color {
        let hr = heartRateMonitor.currentHeartRate
        let maxHR = 208.0 - 0.7 * 30.0 // 기본 30세 기준
        let percent = hr / maxHR
        switch percent {
        case ..<0.6: return .blue
        case ..<0.7: return .green
        case ..<0.8: return .yellow
        case ..<0.9: return .orange
        default: return .red
        }
    }
}
