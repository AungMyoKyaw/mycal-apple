import SwiftUI
import MyCalCore

struct iOSQuickAddSheet: View {
    @Environment(AppSettings.self) private var settings
    @Environment(EventKitManager.self) private var eventKit
    @Environment(\.dismiss) private var dismiss

    let initialDate: Date
    let editingEvent: CalendarEventItem?

    @State private var title: String
    @State private var startDate: Date
    @State private var endDate: Date
    @State private var isAllDay: Bool
    @State private var notes: String
    @State private var selectedCalendarID: String?
    @State private var errorMessage: String?

    init(initialDate: Date, editingEvent: CalendarEventItem? = nil) {
        self.initialDate = initialDate
        self.editingEvent = editingEvent
        _title = State(initialValue: editingEvent?.title ?? "")
        _startDate = State(initialValue: editingEvent?.startDate ?? initialDate)
        _endDate = State(initialValue: editingEvent?.endDate ?? initialDate.addingTimeInterval(3600))
        _isAllDay = State(initialValue: editingEvent?.isAllDay ?? false)
        _notes = State(initialValue: editingEvent?.notes ?? "")
        _selectedCalendarID = State(initialValue: editingEvent?.calendarIdentifier)
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField(settings.language == .myanmar ? "ပွဲအမည်" : "Event title", text: $title)
                Toggle(settings.language == .myanmar ? "တစ်နေ့လုံး" : "All-day", isOn: $isAllDay)

                if isAllDay {
                    DatePicker(settings.language == .myanmar ? "ရက်စွဲ" : "Date", selection: $startDate, displayedComponents: .date)
                } else {
                    DatePicker(settings.language == .myanmar ? "စတင်ချိန်" : "Starts", selection: $startDate, displayedComponents: [.date, .hourAndMinute])
                    DatePicker(settings.language == .myanmar ? "ပြီးဆုံးချိန်" : "Ends", selection: $endDate, displayedComponents: [.date, .hourAndMinute])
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
                    .lineLimit(2...4)

                let mm = CalendarEngine.myanmarDate(from: startDate)
                Text(L10n.fullMyanmarDateString(mm, language: settings.language, numerals: settings.numerals))
                    .foregroundStyle(ThemeTokens.gold)
                    .myanmarSafe(lineSpacing: 2)

                if let errorMessage {
                    Text(errorMessage)
                        .font(.system(size: 12))
                        .foregroundStyle(ThemeTokens.vermilion)
                }

                if let editingEvent {
                    Section {
                        Button(settings.language == .myanmar ? "ဖျက်ရန်" : "Delete Event", role: .destructive) {
                            do {
                                try eventKit.deleteEvent(id: editingEvent.id)
                                eventKit.loadEvents(forMonthContaining: startDate, settings: settings)
                                dismiss()
                            } catch {
                                errorMessage = error.localizedDescription
                            }
                        }
                    }
                }
            }
            .navigationTitle(
                editingEvent == nil
                    ? (settings.language == .myanmar ? "ပွဲအသစ်" : "New Event")
                    : (settings.language == .myanmar ? "ပွဲပြင်ဆင်ရန်" : "Edit Event")
            )
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.cancel(settings.language)) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(editingEvent == nil ? (settings.language == .myanmar ? "ထည့်ရန်" : "Add") : (settings.language == .myanmar ? "သိမ်းရန်" : "Save")) {
                        saveEvent()
                    }
                }
            }
        }
    }

    private func saveEvent() {
        let cal = Calendar.gregorianCivil
        let finalStart = isAllDay ? cal.startOfDay(for: startDate) : startDate
        let finalEnd: Date
        if isAllDay {
            finalEnd = cal.date(byAdding: .day, value: 1, to: finalStart) ?? finalStart.addingTimeInterval(86400)
        } else {
            finalEnd = endDate > finalStart ? endDate : finalStart.addingTimeInterval(3600)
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
            eventKit.loadEvents(forMonthContaining: finalStart, settings: settings)
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
