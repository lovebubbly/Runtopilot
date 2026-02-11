import SwiftUI

@main
struct RuntopilotWatchApp: App {
    @StateObject private var heartRateMonitor = HeartRateMonitor()
    @StateObject private var phoneConnector = PhoneConnector()

    var body: some Scene {
        WindowGroup {
            WatchWorkoutView()
                .environmentObject(heartRateMonitor)
                .environmentObject(phoneConnector)
                .onAppear {
                    heartRateMonitor.onHeartRateUpdate = { bpm in
                        let data = HeartRateData(bpm: bpm)
                        phoneConnector.sendHeartRate(data)
                    }
                    phoneConnector.onCoachingReceived = { speed, incline, message in
                        heartRateMonitor.updateCoaching(
                            speed: speed,
                            incline: incline,
                            message: message
                        )
                    }
                }
        }
    }
}
