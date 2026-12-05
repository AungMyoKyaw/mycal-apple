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

    private var menuBarMoonSymbol: String {
        switch todayMM.moonPhase {
        case .full: return "moonphase.full.moon"
        case .new: return "moonphase.new.moon"
        case .waxing: return "moonphase.waxing.gibbous"
        case .waning: return "moonphase.waning.gibbous"
        }
    }

    private var myanmarNumerals: NumeralStyle {
        settings.language == .myanmar ? .myanmar : .western
    }

    var body: some Scene {
        WindowGroup("MyCal", id: "main") {
            MacMainView(selectedDate: $selectedDate)
                .environment(settings)
                .environment(eventKit)
                .preferredColorScheme(settings.preferredColorScheme)
                .frame(minWidth: 960, minHeight: 680)
                .onOpenURL { url in
                    if let target = DateShareHelper.parseDeepLink(url) {
                        selectedDate = target
                    }
                }
        }
        .defaultSize(width: 1180, height: 780)

        MenuBarExtra {
            MacMenuBarPopoverView(selectedDate: $selectedDate)
                .environment(settings)
                .environment(eventKit)
                .preferredColorScheme(settings.preferredColorScheme)
        } label: {
            HStack(spacing: 4) {
                Image(systemName: menuBarMoonSymbol)
                Text("\(L10n.monthName(todayMM.month, language: settings.language)) \(L10n.formatNumber(todayMM.fortnightDay, numerals: myanmarNumerals))")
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
