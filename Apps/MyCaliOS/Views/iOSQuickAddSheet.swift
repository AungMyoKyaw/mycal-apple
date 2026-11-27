import SwiftUI
import MyCalCore

struct iOSQuickAddSheet: View {
    @Environment(AppSettings.self) private var settings
    @Environment(EventKitManager.self) private var eventKit
    @Environment(\.dismiss) private var dismiss

    let initialDate: Date
    @State private var title = ""
    @State private var date: Date
    @State private var selectedCalendarID: String?
    @State private var errorMessage: String?

    init(initialDate: Date) {
        self.initialDate = initialDate
        _date = State(initialValue: initialDate)
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("Event title", text: $title)
                DatePicker("Date", selection: $date, displayedComponents: [.date, .hourAndMinute])
                if !eventKit.calendars.isEmpty {
                    Picker("Calendar", selection: $selectedCalendarID) {
                        Text("Default").tag(String?.none)
                        ForEach(eventKit.calendars, id: \.calendarIdentifier) { cal in
                            Text(cal.title).tag(Optional(cal.calendarIdentifier))
                        }
                    }
                }
                let mm = CalendarEngine.myanmarDate(from: date)
                Text(L10n.fullMyanmarDateString(mm, language: settings.language, numerals: settings.numerals))
                    .foregroundStyle(ThemeTokens.gold)
                    .myanmarSafe(lineSpacing: 2)
                if let errorMessage {
                    Text(errorMessage)
                        .font(.system(size: 12))
                        .foregroundStyle(ThemeTokens.vermilion)
                }
            }
            .navigationTitle("New Event")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.cancel(settings.language)) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        do {
                            try eventKit.addEvent(
                                title: title.isEmpty ? "MyCal Event" : title,
                                startDate: date,
                                endDate: date.addingTimeInterval(3600),
                                calendarIdentifier: selectedCalendarID
                            )
                            eventKit.loadEvents(forMonthContaining: date, settings: settings)
                            dismiss()
                        } catch {
                            errorMessage = error.localizedDescription
                        }
                    }
                }
            }
        }
    }
}
