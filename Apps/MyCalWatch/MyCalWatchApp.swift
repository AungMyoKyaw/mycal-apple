import SwiftUI
import MyCalCore

@main
struct MyCalWatchApp: App {
    @State private var settings = AppSettings.shared

    var body: some Scene {
        WindowGroup {
            TabView {
                WatchTodayView()
                WatchUpcomingView()
                WatchThingyanView()
            }
            .tabViewStyle(.verticalPage)
            .environment(settings)
        }
    }
}
