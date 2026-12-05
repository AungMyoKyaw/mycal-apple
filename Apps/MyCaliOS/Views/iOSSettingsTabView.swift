import SwiftUI
import MyCalCore

struct iOSSettingsTabView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(EventKitManager.self) private var eventKit
    @Environment(\.dismiss) private var dismiss

    @State private var showICSExport = false

    var body: some View {
        NavigationStack {
            Form {
                languageSection
                eventKitSection
                remindersSection
                exportSection

                Section {
                    Text("MyCal · Offline-first · Zero Tracking")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                }
            }
            .navigationTitle(L10n.settingsTab(settings.language))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(settings.language == .myanmar ? "ပြီးပြီ" : "Done") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showICSExport) {
                ICSExportSheet()
                    .environment(settings)
            }
            .onChange(of: settings.sabbathEveHour) { _, _ in syncNotifications() }
            .onChange(of: settings.sabbathDayHour) { _, _ in syncNotifications() }
            .onChange(of: settings.sabbathEveReminderEnabled) { _, _ in syncNotifications() }
            .onChange(of: settings.sabbathDayReminderEnabled) { _, _ in syncNotifications() }
            .onChange(of: settings.publicHolidaysReminderEnabled) { _, _ in syncNotifications() }
            .onChange(of: settings.thingyanReminderEnabled) { _, _ in syncNotifications() }
            .onChange(of: settings.fullNewMoonReminderEnabled) { _, _ in syncNotifications() }
            .onChange(of: settings.lunarEventsReminderEnabled) { _, _ in syncNotifications() }
        }
    }

    private var languageSection: some View {
        @Bindable var bindable = settings
        return Section(settings.language == .myanmar ? "ဘာသာစကားနှင့် အသွင်အပြင်" : "Language & Appearance") {
            Picker(settings.language == .myanmar ? "ဘာသာစကား" : "Language", selection: $bindable.language) {
                ForEach(AppLanguage.allCases, id: \.self) { lang in
                    Text(lang.displayName).tag(lang)
                }
            }

            Picker(settings.language == .myanmar ? "ဂဏန်း" : "Numerals", selection: $bindable.numerals) {
                ForEach(NumeralStyle.allCases, id: \.self) { style in
                    Text(style.displayName).tag(style)
                }
            }

            Picker(settings.language == .myanmar ? "အရောင်အသွေး" : "Appearance", selection: $bindable.theme) {
                ForEach(AppTheme.allCases, id: \.self) { theme in
                    Text(themeLabel(theme)).tag(theme)
                }
            }
        }
    }

    private var eventKitSection: some View {
        @Bindable var bindable = settings
        return Section(settings.language == .myanmar ? "Apple Calendar (EventKit)" : "Apple Calendar (EventKit)") {
            Toggle(settings.language == .myanmar ? "Apple Calendar ပွဲများပြရန်" : "Overlay Apple Events", isOn: $bindable.overlayAppleEvents)
            if !eventKit.calendars.isEmpty {
                DisclosureGroup(settings.language == .myanmar ? "ပြသမည့် ပြက္ခဒိန်များ" : "Visible Calendars") {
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
    }

    private var remindersSection: some View {
        @Bindable var bindable = settings
        return Section(settings.language == .myanmar ? "သတိပေးချက်များ" : "Reminders") {
            Toggle(settings.language == .myanmar ? "အဖိတ်နေ့" : "Sabbath Eve", isOn: $bindable.sabbathEveReminderEnabled)
            if settings.sabbathEveReminderEnabled {
                DatePicker(settings.language == .myanmar ? "အချိန်" : "Time", selection: $bindable.sabbathEveTimeDate, displayedComponents: .hourAndMinute)
            }

            Toggle(settings.language == .myanmar ? "ဥပုသ်နေ့" : "Sabbath Day", isOn: $bindable.sabbathDayReminderEnabled)
            if settings.sabbathDayReminderEnabled {
                DatePicker(settings.language == .myanmar ? "အချိန်" : "Time", selection: $bindable.sabbathDayTimeDate, displayedComponents: .hourAndMinute)
            }

            Toggle(settings.language == .myanmar ? "ရုံးပိတ်ရက်များ" : "Public Holidays (8:00 AM)", isOn: $bindable.publicHolidaysReminderEnabled)
            Toggle(settings.language == .myanmar ? "သင်္ကြန်ရက်များ" : "Thingyan & New Year (8:00 AM)", isOn: $bindable.thingyanReminderEnabled)
            Toggle(settings.language == .myanmar ? "လပြည့် / လကွယ်နေ့များ" : "Full Moon & New Moon (7:30 AM)", isOn: $bindable.fullNewMoonReminderEnabled)
            Toggle(settings.language == .myanmar ? "ကိုယ်ပိုင် မြန်မာရက်ပွဲများ" : "Personal Lunar Events (8:30 AM)", isOn: $bindable.lunarEventsReminderEnabled)
        }
    }

    private var exportSection: some View {
        Section(settings.language == .myanmar ? "ထုတ်ယူရန်" : "Export") {
            Button {
                showICSExport = true
            } label: {
                Label(
                    settings.language == .myanmar ? "Apple Calendar (.ics) ထုတ်ရန်" : "Export .ics for Apple Calendar…",
                    systemImage: "square.and.arrow.up"
                )
            }
        }
    }

    private func syncNotifications() {
        Task {
            await NotificationScheduler.shared.syncRollingSchedule(settings: settings)
        }
    }

    private func themeLabel(_ theme: AppTheme) -> String {
        if settings.language == .myanmar {
            switch theme {
            case .system: return "စနစ်အတိုင်း"
            case .light: return "အလင်း"
            case .dark: return "အမှောင်"
            }
        }
        return theme.displayName
    }
}
