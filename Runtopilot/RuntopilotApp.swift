import SwiftUI

@main
struct RuntopilotApp: App {
    @StateObject private var watchConnector = WatchConnector()
    @StateObject private var coachingViewModel = CoachingViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(watchConnector)
                .environmentObject(coachingViewModel)
                .onAppear {
                    watchConnector.onHeartRateReceived = { data in
                        coachingViewModel.handleHeartRate(data)
                    }
                }
        }
    }
}
