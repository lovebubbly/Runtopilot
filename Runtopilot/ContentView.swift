import SwiftUI

struct ContentView: View {
    @EnvironmentObject var coachingVM: CoachingViewModel
    @State private var showProfile = false
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem {
                    Label("대시보드", systemImage: "heart.circle.fill")
                }
                .tag(0)

            LiveCoachingView()
                .tabItem {
                    Label("코칭", systemImage: "figure.run")
                }
                .tag(1)

            SessionHistoryView()
                .tabItem {
                    Label("기록", systemImage: "chart.bar.fill")
                }
                .tag(2)
        }
        .tint(.orange)
        .sheet(isPresented: $showProfile) {
            ProfileSetupView()
        }
        .onAppear {
            // 프로필 미설정 시 설정 화면 표시
            let profile = RunnerProfile.load()
            if profile.age == RunnerProfile.default.age {
                showProfile = true
            }
        }
    }
}
