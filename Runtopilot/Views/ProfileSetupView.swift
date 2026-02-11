import SwiftUI

struct ProfileSetupView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var age: Double = 30
    @State private var restingHR: Double = 65
    @State private var fitnessLevel: FitnessLevel = .intermediate
    @State private var speedUnit: SpeedUnit = .kmh

    var body: some View {
        NavigationStack {
            Form {
                Section("기본 정보") {
                    VStack(alignment: .leading) {
                        Text("나이: \(Int(age))세")
                            .font(.headline)
                        Slider(value: $age, in: 15...80, step: 1)
                            .tint(.orange)
                        Text("최대심박수: \(Int(maxHR)) BPM (자동계산)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    VStack(alignment: .leading) {
                        Text("안정시 심박수: \(Int(restingHR)) BPM")
                            .font(.headline)
                        Slider(value: $restingHR, in: 40...100, step: 1)
                            .tint(.red)
                        Text("아침 기상 직후 측정한 심박수")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Section("운동 수준") {
                    Picker("피트니스 레벨", selection: $fitnessLevel) {
                        ForEach(FitnessLevel.allCases, id: \.self) { level in
                            Text(level.displayName).tag(level)
                        }
                    }
                    .pickerStyle(.segmented)

                    VStack(alignment: .leading, spacing: 4) {
                        Text("기본 속도: \(String(format: "%.1f", fitnessLevel.baseSpeed)) km/h")
                        Text("최대 속도: \(String(format: "%.1f", fitnessLevel.maxSpeed)) km/h")
                        Text("최대 인클라인: \(String(format: "%.1f", fitnessLevel.maxIncline))%")
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }

                Section("속도 단위") {
                    Picker("단위", selection: $speedUnit) {
                        ForEach(SpeedUnit.allCases, id: \.self) { unit in
                            Text(unit.displayName).tag(unit)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("러너스하이 존") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("목표 심박수 범위")
                            .font(.headline)
                        HStack {
                            Text("\(Int(maxHR * 0.70))")
                                .font(.title2.bold())
                                .foregroundStyle(.orange)
                            Text("~")
                                .foregroundStyle(.secondary)
                            Text("\(Int(maxHR * 0.85))")
                                .font(.title2.bold())
                                .foregroundStyle(.red)
                            Text("BPM")
                                .foregroundStyle(.secondary)
                        }
                        Text("이 범위에서 20분 이상 유지하면 러너스하이가 올 수 있어요")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Section {
                    // 심박수 존 요약
                    ForEach(HeartRateZoneCalculator.Zone.allCases, id: \.rawValue) { zone in
                        let calc = HeartRateZoneCalculator(profile: currentProfile)
                        let range = calc.heartRateRange(for: zone)
                        HStack {
                            Circle()
                                .fill(zoneColor(zone))
                                .frame(width: 10, height: 10)
                            Text(zone.displayName)
                                .font(.subheadline)
                            Spacer()
                            Text("\(Int(range.lowerBound)) - \(Int(range.upperBound))")
                                .font(.subheadline.monospacedDigit())
                                .foregroundStyle(.secondary)
                        }
                    }
                } header: {
                    Text("심박수 존 설정")
                }
            }
            .navigationTitle("프로필 설정")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("저장") {
                        save()
                        dismiss()
                    }
                    .bold()
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button("취소") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                loadProfile()
            }
        }
    }

    // MARK: - Helpers

    private var maxHR: Double {
        208.0 - 0.7 * age
    }

    private var currentProfile: RunnerProfile {
        RunnerProfile(
            age: Int(age),
            restingHeartRate: restingHR,
            fitnessLevel: fitnessLevel,
            preferredUnit: speedUnit
        )
    }

    private func loadProfile() {
        let profile = RunnerProfile.load()
        age = Double(profile.age)
        restingHR = profile.restingHeartRate
        fitnessLevel = profile.fitnessLevel
        speedUnit = profile.preferredUnit
    }

    private func save() {
        currentProfile.save()
    }

    private func zoneColor(_ zone: HeartRateZoneCalculator.Zone) -> Color {
        switch zone {
        case .zone1: return .blue
        case .zone2: return .green
        case .zone3: return .yellow
        case .zone4: return .orange
        case .zone5: return .red
        }
    }
}
