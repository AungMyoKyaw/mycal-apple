import SwiftUI
import MyCalCore

@main
struct MyCalMacApp: App {
    @State private var settings = AppSettings.shared
    @State private var eventKit = EventKitManager.shared
    @State private var selectedDate = Date()

    private var todayMM: MyanmarDate {
        CalendarEngine.myanmarDate(from: Date())
    }

    var body: some Scene {
        WindowGroup("MyCal", id: "main") {
            MacMainView(selectedDate: $selectedDate)
                .environment(settings)
                .environment(eventKit)
                .preferredColorScheme(settings.preferredColorScheme)
                .frame(minWidth: 1040, minHeight: 720)
                .task {
                    await eventKit.requestAccessIfNeeded()
                    eventKit.loadEvents(forMonthContaining: selectedDate, settings: settings)
                    await NotificationScheduler.shared.requestPermissionAndSync(settings: settings)
                }
        }
        .defaultSize(width: 1280, height: 820)

        MenuBarExtra {
            MacMenuBarPopoverView(selectedDate: $selectedDate)
                .environment(settings)
                .environment(eventKit)
                .preferredColorScheme(settings.preferredColorScheme)
        } label: {
            HStack(spacing: 4) {
                Image(systemName: todayMM.moonPhase == .full ? "moonphase.full.moon" : "moonphase.waning.gibbous")
                Text("\(L10n.monthName(todayMM.month, language: settings.language)) \(L10n.formatNumber(todayMM.fortnightDay, numerals: settings.numerals))")
            }
        }
        .menuBarExtraStyle(.window)

        Settings {
            MacSettingsView()
                .environment(settings)
                .environment(eventKit)
                .preferredColorScheme(settings.preferredColorScheme)
        }
    }
}
