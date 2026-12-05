import SwiftUI
import MyCalCore

struct MacQuickAddSheet: View {
    @Environment(AppSettings.self) private var settings
    @Environment(EventKitManager.self) private var eventKit
    @Environment(\.dismiss) private var dismiss

    let initialDate: Date
    let editingEvent: CalendarEventItem?

    @State private var title: String
    @State private var date: Date
    @State private var startTime: Date
    @State private var endTime: Date
    @State private var isAllDay: Bool
    @State private var notes: String
    @State private var selectedCalendarID: String?
    @State private var errorMessage: String?

    init(initialDate: Date, editingEvent: CalendarEventItem? = nil) {
        self.initialDate = initialDate
        self.editingEvent = editingEvent
        _title = State(initialValue: editingEvent?.title ?? "")
        _date = State(initialValue: editingEvent?.startDate ?? initialDate)
        _startTime = State(initialValue: editingEvent?.startDate ?? initialDate)
        _endTime = State(initialValue: editingEvent?.endDate ?? initialDate.addingTimeInterval(3600))
        _isAllDay = State(initialValue: editingEvent?.isAllDay ?? false)
        _notes = State(initialValue: editingEvent?.notes ?? "")
        _selectedCalendarID = State(initialValue: editingEvent?.calendarIdentifier)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(editingEvent == nil ? L10n.addEvent(settings.language) : (settings.language == .myanmar ? "ပွဲပြင်ဆင်ရန်" : "Edit Event"))
                .font(MyCalTypography.screenTitle())

            TextField(settings.language == .myanmar ? "ပွဲအမည်" : "Event title", text: $title)
                .textFieldStyle(.roundedBorder)

            DatePicker(settings.language == .myanmar ? "ရက်စွဲ" : "Date", selection: $date, displayedComponents: .date)
            Toggle(settings.language == .myanmar ? "တစ်နေ့လုံး" : "All-day", isOn: $isAllDay)

            if !isAllDay {
                HStack {
                    DatePicker(settings.language == .myanmar ? "စတင်ချိန်" : "Start", selection: $startTime, displayedComponents: .hourAndMinute)
                    DatePicker(settings.language == .myanmar ? "ပြီးဆုံးချိန်" : "End", selection: $endTime, displayedComponents: .hourAndMinute)
                }
            }

            if !eventKit.calendars.isEmpty {
                Picker(settings.language == .myanmar ? "ပြက္ခဒိန်" : "Calendar", selection: $selectedCalendarID) {
                    Text(settings.language == .myanmar ? "မူလ" : "Default").tag(String?.none)
                    ForEach(eventKit.calendars, id: \.calendarIdentifier) { cal in
                        Text(cal.title).tag(Optional(cal.calendarIdentifier))
                    }
                }
            }

            TextField(settings.language == .myanmar ? "မှတ်စု (Optional)" : "Notes (optional)", text: $notes, axis: .vertical)
                .textFieldStyle(.roundedBorder)
                .lineLimit(2...4)

            if let errorMessage {
                Text(errorMessage)
                    .font(.system(size: 12))
                    .foregroundStyle(ThemeTokens.vermilion)
            }

            HStack {
                if let editingEvent {
                    Button(settings.language == .myanmar ? "ဖျက်ရန်" : "Delete", role: .destructive) {
                        do {
                            try eventKit.deleteEvent(id: editingEvent.id)
                            eventKit.loadEvents(forMonthContaining: date, settings: settings)
                            dismiss()
                        } catch {
                            errorMessage = error.localizedDescription
                        }
                    }
                }
                Spacer()
                Button(L10n.cancel(settings.language)) { dismiss() }
                Button(editingEvent == nil ? L10n.addEvent(settings.language) : (settings.language == .myanmar ? "သိမ်းရန်" : "Save")) {
                    saveEvent()
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(20)
        .frame(width: 440)
    }

    private func saveEvent() {
        let cal = Calendar.gregorianCivil
        let finalStart: Date
        let finalEnd: Date
        if isAllDay {
            finalStart = cal.startOfDay(for: date)
            finalEnd = cal.date(byAdding: .day, value: 1, to: finalStart) ?? finalStart.addingTimeInterval(86400)
        } else {
            let startComps = cal.dateComponents([.hour, .minute], from: startTime)
            let endComps = cal.dateComponents([.hour, .minute], from: endTime)
            finalStart = cal.date(bySettingHour: startComps.hour ?? 9, minute: startComps.minute ?? 0, second: 0, of: date) ?? date
            let candidateEnd = cal.date(bySettingHour: endComps.hour ?? 10, minute: endComps.minute ?? 0, second: 0, of: date) ?? finalStart.addingTimeInterval(3600)
            finalEnd = candidateEnd > finalStart ? candidateEnd : finalStart.addingTimeInterval(3600)
        }

        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let eventTitle = cleanTitle.isEmpty ? "MyCal Event" : cleanTitle

        do {
            if let editingEvent {
                try eventKit.updateEvent(
                    id: editingEvent.id,
                    title: eventTitle,
                    startDate: finalStart,
                    endDate: finalEnd,
                    isAllDay: isAllDay,
                    calendarIdentifier: selectedCalendarID,
                    notes: notes
                )
            } else {
                try eventKit.addEvent(
                    title: eventTitle,
                    startDate: finalStart,
                    endDate: finalEnd,
                    isAllDay: isAllDay,
                    calendarIdentifier: selectedCalendarID,
                    notes: notes
                )
            }
            eventKit.loadEvents(forMonthContaining: date, settings: settings)
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
