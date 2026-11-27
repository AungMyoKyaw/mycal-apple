import SwiftUI

struct iOSSettingsTabView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(EventKitManager.self) private var eventKit

    var body: some View {
        @Bindable var settings = settings
        NavigationStack {
            Form {
                Section("Language & Display") {
                    Picker("App Language", selection: $settings.language) {
                        ForEach(AppLanguage.allCases, id: \.self) { Text($0.displayName).tag($0) }
                    }
                    Picker("Numerals", selection: $settings.numerals) {
                        ForEach(NumeralStyle.allCases, id: \.self) { Text($0.displayName).tag($0) }
                    }
                    Picker("Theme", selection: $settings.theme) {
                        ForEach(AppTheme.allCases, id: \.self) { Text($0.displayName).tag($0) }
                    }
                }

                Section("Apple Calendar (EventKit)") {
                    Toggle("Overlay Apple Events", isOn: $settings.overlayAppleEvents)
                    if !eventKit.calendars.isEmpty {
                        NavigationLink("Visible Calendars") {
                            List(eventKit.calendars, id: \.calendarIdentifier) { cal in
                                Toggle(cal.title, isOn: Binding(
                                    get: { settings.isCalendarVisible(cal.calendarIdentifier) },
                                    set: { enabled in
                                        settings.setCalendarVisible(cal.calendarIdentifier, enabled: enabled, allIDs: eventKit.calendars.map(\.calendarIdentifier))
                                        eventKit.loadEvents(forMonthContaining: Date(), settings: settings)
                                    }
                                ))
                            }
                            .navigationTitle("Visible Calendars")
                        }
                    }
                }

                Section("Sabbath & Holiday Reminders") {
                    Toggle("Sabbath Eve", isOn: $settings.sabbathEveReminderEnabled)
                    if settings.sabbathEveReminderEnabled {
                        DatePicker("Sabbath Eve Time", selection: $settings.sabbathEveTimeDate, displayedComponents: .hourAndMinute)
                    }
                    Toggle("Sabbath Day", isOn: $settings.sabbathDayReminderEnabled)
                    if settings.sabbathDayReminderEnabled {
                        DatePicker("Sabbath Day Time", selection: $settings.sabbathDayTimeDate, displayedComponents: .hourAndMinute)
                    }
                    Toggle("Public Holidays & Thingyan", isOn: $settings.publicHolidaysReminderEnabled)
                }

                Section {
                    Text("MyCal v1.0 · Offline-first · Zero Tracking")
                        .font(.system(size: 12))
                        .foregroundStyle(ThemeTokens.textTertiary)
                        .frame(maxWidth: .infinity, alignment: .center)
                }
            }
            .navigationTitle(L10n.settingsTab(settings.language))
            .onChange(of: settings.sabbathEveHour) { _, _ in Task { await NotificationScheduler.shared.syncRollingSchedule(settings: settings) } }
            .onChange(of: settings.sabbathDayHour) { _, _ in Task { await NotificationScheduler.shared.syncRollingSchedule(settings: settings) } }
        }
    }
}
