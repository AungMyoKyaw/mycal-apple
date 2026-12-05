import SwiftUI
import ServiceManagement

struct MacSettingsView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(EventKitManager.self) private var eventKit
    @State private var launchAtLogin = (SMAppService.mainApp.status == .enabled)
    @State private var loginItemError: String?
    @State private var showICSExport = false

    var body: some View {
        @Bindable var settings = settings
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
                Toggle("Launch at Login", isOn: $launchAtLogin)
                    .onChange(of: launchAtLogin) { _, enabled in
                        do {
                            if enabled { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
                            loginItemError = nil
                        } catch {
                            loginItemError = error.localizedDescription
                            launchAtLogin = (SMAppService.mainApp.status == .enabled)
                        }
                    }
                if let loginItemError {
                    Text(loginItemError).font(.system(size: 11)).foregroundStyle(ThemeTokens.vermilion)
                }
            }

            Section("Apple Calendar (EventKit)") {
                Toggle("Overlay Apple Events", isOn: $settings.overlayAppleEvents)
                if !eventKit.calendars.isEmpty {
                    DisclosureGroup("Visible Calendars") {
                        ForEach(eventKit.calendars, id: \.calendarIdentifier) { cal in
                            Toggle(cal.title, isOn: Binding(
                                get: { settings.isCalendarVisible(cal.calendarIdentifier) },
                                set: { enabled in
                                    settings.setCalendarVisible(cal.calendarIdentifier, enabled: enabled, allIDs: eventKit.calendars.map(\.calendarIdentifier))
                                    eventKit.loadEvents(forMonthContaining: Date(), settings: settings)
                                }
                            ))
                        }
                    }
                }
            }

            Section("Sabbath & Holiday Reminders") {
                HStack {
                    Toggle("Sabbath Eve", isOn: $settings.sabbathEveReminderEnabled)
                    Spacer()
                    DatePicker("", selection: $settings.sabbathEveTimeDate, displayedComponents: .hourAndMinute)
                        .labelsHidden()
                        .disabled(!settings.sabbathEveReminderEnabled)
                }
                HStack {
                    Toggle("Sabbath Day", isOn: $settings.sabbathDayReminderEnabled)
                    Spacer()
                    DatePicker("", selection: $settings.sabbathDayTimeDate, displayedComponents: .hourAndMinute)
                        .labelsHidden()
                        .disabled(!settings.sabbathDayReminderEnabled)
                }
                Toggle("Public Holidays (8:00 AM)", isOn: $settings.publicHolidaysReminderEnabled)
                Toggle("Thingyan & Myanmar New Year (8:00 AM)", isOn: $settings.thingyanReminderEnabled)
                Toggle("Full Moon & New Moon (7:30 AM)", isOn: $settings.fullNewMoonReminderEnabled)
                Toggle("Personal Lunar Events (8:30 AM)", isOn: $settings.lunarEventsReminderEnabled)
            }

            Section("Export") {
                Button("Export .ics for Apple Calendar…") {
                    showICSExport = true
                }
            }
        }
        .formStyle(.grouped)
        .frame(width: 480, height: 500)
        .sheet(isPresented: $showICSExport) {
            ICSExportSheet()
                .environment(settings)
        }
        .onChange(of: settings.sabbathEveHour) { _, _ in Task { await NotificationScheduler.shared.syncRollingSchedule(settings: settings) } }
        .onChange(of: settings.sabbathDayHour) { _, _ in Task { await NotificationScheduler.shared.syncRollingSchedule(settings: settings) } }
        .onChange(of: settings.sabbathEveReminderEnabled) { _, _ in Task { await NotificationScheduler.shared.syncRollingSchedule(settings: settings) } }
        .onChange(of: settings.sabbathDayReminderEnabled) { _, _ in Task { await NotificationScheduler.shared.syncRollingSchedule(settings: settings) } }
        .onChange(of: settings.publicHolidaysReminderEnabled) { _, _ in Task { await NotificationScheduler.shared.syncRollingSchedule(settings: settings) } }
        .onChange(of: settings.thingyanReminderEnabled) { _, _ in Task { await NotificationScheduler.shared.syncRollingSchedule(settings: settings) } }
        .onChange(of: settings.fullNewMoonReminderEnabled) { _, _ in Task { await NotificationScheduler.shared.syncRollingSchedule(settings: settings) } }
        .onChange(of: settings.lunarEventsReminderEnabled) { _, _ in Task { await NotificationScheduler.shared.syncRollingSchedule(settings: settings) } }
    }
}
