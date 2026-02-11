import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var coachingVM: CoachingViewModel
    @EnvironmentObject var watchConnector: WatchConnector

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // 연결 상태
                    connectionStatusCard

                    // 심박수 카드
                    heartRateCard

                    // 러너스하이 진행도
                    runnerHighProgressCard

                    // 빠른 시작 버튼
                    startButton
                }
                .padding()
            }
            .navigationTitle("Runtopilot")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        ProfileSetupView()
                    } label: {
                        Image(systemName: "person.circle")
                    }
                }
            }
        }
    }

    // MARK: - Components

    private var connectionStatusCard: some View {
        HStack {
            Circle()
                .fill(watchConnector.isConnected ? .green : .red)
                .frame(width: 10, height: 10)
            Text(watchConnector.isConnected ? "Apple Watch 연결됨" : "Apple Watch 연결 안됨")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
    }

    private var heartRateCard: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "heart.fill")
                    .foregroundStyle(.red)
                    .font(.title2)
                Text("현재 심박수")
                    .font(.headline)
                Spacer()
            }

            if let hr = coachingVM.currentHeartRate {
                HStack(alignment: .firstTextBaseline) {
                    Text("\(Int(hr))")
                        .font(.system(size: 64, weight: .bold, design: .rounded))
                        .foregroundStyle(zoneColor(for: hr))
                    Text("BPM")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                    Spacer()
                }

                // 심박수 존 표시
                HStack {
                    Text(coachingVM.currentZoneDisplay)
                        .font(.subheadline.bold())
                        .foregroundStyle(zoneColor(for: hr))
                    Spacer()
                    Text("Max HR: \(Int(coachingVM.profile.maxHeartRate))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            } else {
                Text("심박수 대기 중...")
                    .font(.title2)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private var runnerHighProgressCard: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "flame.fill")
                    .foregroundStyle(.orange)
                Text("러너스하이 게이지")
                    .font(.headline)
                Spacer()
            }

            // 프로그레스 바
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(.gray.opacity(0.2))
                    RoundedRectangle(cornerRadius: 8)
                        .fill(
                            LinearGradient(
                                colors: [.orange, .red],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geo.size.width * coachingVM.runnerHighProgress)
                        .animation(.easeInOut(duration: 0.5), value: coachingVM.runnerHighProgress)
                }
            }
            .frame(height: 12)

            HStack {
                Text(coachingVM.runnerHighStatusMessage)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                if coachingVM.isInRunnerHighZone {
                    Text("\(Int(coachingVM.timeInZone / 60))분 째")
                        .font(.subheadline.bold())
                        .foregroundStyle(.orange)
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private var startButton: some View {
        Button {
            if coachingVM.isSessionActive {
                coachingVM.stopSession()
            } else {
                coachingVM.startSession()
            }
        } label: {
            HStack {
                Image(systemName: coachingVM.isSessionActive ? "stop.fill" : "play.fill")
                Text(coachingVM.isSessionActive ? "세션 종료" : "러닝 시작")
                    .font(.headline)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(coachingVM.isSessionActive ? .red : .orange, in: RoundedRectangle(cornerRadius: 16))
            .foregroundStyle(.white)
        }
    }

    private func zoneColor(for hr: Double) -> Color {
        let calc = HeartRateZoneCalculator(profile: coachingVM.profile)
        let zone = calc.zone(for: hr)
        switch zone {
        case .zone1: return .blue
        case .zone2: return .green
        case .zone3: return .yellow
        case .zone4: return .orange
        case .zone5: return .red
        }
    }
}
