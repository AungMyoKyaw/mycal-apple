import SwiftUI
import MyCalCore

enum iOSTab: Hashable {
    case calendar
    case today
    case converter
}

@main
struct MyCaliOSApp: App {
    @State private var settings = AppSettings.shared
    @State private var eventKit = EventKitManager.shared
    @State private var selectedTab: iOSTab = .calendar
    @State private var displayedMonth = Date()
    @State private var selectedDate = Date()

    var body: some Scene {
        WindowGroup {
            TabView(selection: $selectedTab) {
                Tab(L10n.calendarTab(settings.language), systemImage: "calendar", value: .calendar) {
                    iOSCalendarTabView(
                        displayedMonth: $displayedMonth,
                        selectedDate: $selectedDate
                    )
                }

                Tab(L10n.today(settings.language), systemImage: "sun.max", value: .today) {
                    iOSTodayTabView(onSelectDate: { date in
                        displayedMonth = date
                        selectedDate = date
                        selectedTab = .calendar
                    })
                }

                Tab(L10n.converterTab(settings.language), systemImage: "arrow.left.arrow.right", value: .converter) {
                    iOSConverterTabView(onOpenInCalendar: { date in
                        displayedMonth = date
                        selectedDate = date
                        selectedTab = .calendar
                    })
                }
            }
            .tint(ThemeTokens.indigo)
            .environment(settings)
            .environment(eventKit)
            .preferredColorScheme(settings.preferredColorScheme)
            .task {
                await eventKit.requestAccessIfNeeded()
                eventKit.loadEvents(forMonthContaining: displayedMonth, settings: settings)
            }
            .onOpenURL { url in
                if let target = DateShareHelper.parseDeepLink(url) {
                    displayedMonth = target
                    selectedDate = target
                    selectedTab = .calendar
                }
            }
        }
    }
}
