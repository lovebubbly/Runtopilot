import SwiftUI

struct LiveCoachingView: View {
    @EnvironmentObject var coachingVM: CoachingViewModel

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if coachingVM.isSessionActive {
                    activeSessionView
                } else {
                    inactiveView
                }
            }
            .navigationTitle("실시간 코칭")
        }
    }

    // MARK: - Active Session

    private var activeSessionView: some View {
        ScrollView {
            VStack(spacing: 16) {
                // 페이즈 표시
                phaseIndicator

                // 심박수 & 존 표시
                heartRateDisplay

                // 속도 & 인클라인 추천
                recommendationCards

                // 코칭 메시지
                coachingMessageCard

                // 타이머
                timerDisplay
            }
            .padding()
        }
    }

    private var phaseIndicator: some View {
        VStack(spacing: 4) {
            HStack(spacing: 4) {
                ForEach(WorkoutPhase.allCases, id: \.self) { phase in
                    RoundedRectangle(cornerRadius: 4)
                        .fill(phase == coachingVM.currentPhase ? phaseColor(phase) : .gray.opacity(0.3))
                        .frame(height: 6)
                }
            }
            HStack {
                Text(coachingVM.currentPhase?.displayName ?? "대기")
                    .font(.subheadline.bold())
                Spacer()
                Text(coachingVM.currentPhase?.description ?? "")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
    }

    private var heartRateDisplay: some View {
        VStack(spacing: 8) {
            if let hr = coachingVM.currentHeartRate {
                // 심박수 게이지
                ZStack {
                    Circle()
                        .stroke(.gray.opacity(0.2), lineWidth: 12)
                    Circle()
                        .trim(from: 0, to: hrPercent(hr))
                        .stroke(
                            AngularGradient(
                                colors: [.blue, .green, .yellow, .orange, .red],
                                center: .center
                            ),
                            style: StrokeStyle(lineWidth: 12, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                        .animation(.easeInOut(duration: 0.5), value: hr)

                    VStack(spacing: 4) {
                        Image(systemName: "heart.fill")
                            .font(.title3)
                            .foregroundStyle(.red)
                            .symbolEffect(.pulse, options: .repeating)
                        Text("\(Int(hr))")
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                        Text("BPM")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(width: 180, height: 180)

                // 러너스하이 존 범위 표시
                if let range = coachingVM.targetHRRange {
                    Text("목표: \(Int(range.lowerBound)) - \(Int(range.upperBound)) BPM")
                        .font(.subheadline)
                        .foregroundStyle(.orange)
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private var recommendationCards: some View {
        HStack(spacing: 12) {
            // 속도 추천
            VStack(spacing: 8) {
                Image(systemName: "speedometer")
                    .font(.title2)
                    .foregroundStyle(.blue)
                Text("속도")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if let rec = coachingVM.latestRecommendation {
                    let displaySpeed = coachingVM.profile.preferredUnit.convert(rec.recommendedSpeed)
                    Text(String(format: "%.1f", displaySpeed))
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                    Text(coachingVM.profile.preferredUnit.displayName)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    Text("-.-")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))

            // 인클라인 추천
            VStack(spacing: 8) {
                Image(systemName: "arrow.up.right")
                    .font(.title2)
                    .foregroundStyle(.green)
                Text("인클라인")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if let rec = coachingVM.latestRecommendation {
                    Text(String(format: "%.1f", rec.recommendedIncline))
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                    Text("%")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    Text("-.-")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
        }
    }

    private var coachingMessageCard: some View {
        VStack(spacing: 8) {
            if let rec = coachingVM.latestRecommendation {
                HStack {
                    Text(rec.action.emoji)
                        .font(.title)
                    Text(rec.message)
                        .font(.body)
                        .multilineTextAlignment(.leading)
                    Spacer()
                }
            } else {
                Text("러닝을 시작하면 실시간 코칭이 시작돼요")
                    .font(.body)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private var timerDisplay: some View {
        HStack {
            Image(systemName: "timer")
                .foregroundStyle(.secondary)
            Text(coachingVM.elapsedTimeString)
                .font(.system(.title3, design: .monospaced))
            Spacer()
            Button("세션 종료") {
                coachingVM.stopSession()
            }
            .buttonStyle(.borderedProminent)
            .tint(.red)
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Inactive

    private var inactiveView: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: "figure.run")
                .font(.system(size: 80))
                .foregroundStyle(.orange)

            Text("러너스하이를 경험할 준비가 됐나요?")
                .font(.title2.bold())
                .multilineTextAlignment(.center)

            Text("Apple Watch를 착용하고\n러닝을 시작하면 실시간으로\n속도와 인클라인을 코칭해드려요")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Button {
                coachingVM.startSession()
            } label: {
                HStack {
                    Image(systemName: "play.fill")
                    Text("러닝 시작")
                        .font(.headline)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(.orange, in: RoundedRectangle(cornerRadius: 16))
                .foregroundStyle(.white)
            }
            .padding(.horizontal, 40)

            Spacer()
        }
        .padding()
    }

    // MARK: - Helpers

    private func hrPercent(_ hr: Double) -> Double {
        min(hr / coachingVM.profile.maxHeartRate, 1.0)
    }

    private func phaseColor(_ phase: WorkoutPhase) -> Color {
        switch phase {
        case .warmUp: return .blue
        case .buildUp: return .yellow
        case .sustainHigh: return .orange
        case .coolDown: return .green
        }
    }
}
