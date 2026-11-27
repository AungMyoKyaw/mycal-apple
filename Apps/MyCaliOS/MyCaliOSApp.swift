import SwiftUI
import MyCalCore

@main
struct MyCaliOSApp: App {
    @State private var settings = AppSettings.shared
    @State private var eventKit = EventKitManager.shared

    var body: some Scene {
        WindowGroup {
            TabView {
                Tab(L10n.calendarTab(settings.language), systemImage: "calendar") {
                    iOSCalendarTabView()
                }
                Tab(L10n.today(settings.language), systemImage: "sun.max") {
                    iOSTodayTabView()
                }
                Tab(L10n.converterTab(settings.language), systemImage: "arrow.left.arrow.right") {
                    iOSConverterTabView()
                }
                Tab(L10n.settingsTab(settings.language), systemImage: "gearshape") {
                    iOSSettingsTabView()
                }
            }
            .tint(ThemeTokens.indigo)
            .environment(settings)
            .environment(eventKit)
            .preferredColorScheme(settings.preferredColorScheme)
            .task {
                await eventKit.requestAccessIfNeeded()
                eventKit.loadEvents(forMonthContaining: Date(), settings: settings)
                await NotificationScheduler.shared.requestPermissionAndSync(settings: settings)
            }
        }
    }
}
