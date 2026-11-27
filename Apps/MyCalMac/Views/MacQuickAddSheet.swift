import SwiftUI
import MyCalCore

struct MacQuickAddSheet: View {
    @Environment(AppSettings.self) private var settings
    @Environment(EventKitManager.self) private var eventKit
    @Environment(\.dismiss) private var dismiss

    let initialDate: Date
    @State private var title: String = ""
    @State private var date: Date
    @State private var startTime: Date
    @State private var endTime: Date
    @State private var selectedCalendarID: String?
    @State private var errorMessage: String?

    init(initialDate: Date) {
        self.initialDate = initialDate
        _date = State(initialValue: initialDate)
        _startTime = State(initialValue: initialDate)
        _endTime = State(initialValue: initialDate.addingTimeInterval(3600))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Quick Add Event")
                .font(MyCalTypography.screenTitle())
            TextField("Event title", text: $title)
                .textFieldStyle(.roundedBorder)
            DatePicker("Date", selection: $date, displayedComponents: .date)
            HStack {
                DatePicker("Start", selection: $startTime, displayedComponents: .hourAndMinute)
                DatePicker("End", selection: $endTime, displayedComponents: .hourAndMinute)
            }
            if !eventKit.calendars.isEmpty {
                Picker("Calendar", selection: $selectedCalendarID) {
                    Text("Default").tag(String?.none)
                    ForEach(eventKit.calendars, id: \.calendarIdentifier) { cal in
                        Text(cal.title).tag(Optional(cal.calendarIdentifier))
                    }
                }
            }
            if let errorMessage {
                Text(errorMessage)
                    .font(.system(size: 12))
                    .foregroundStyle(ThemeTokens.vermilion)
            }
            HStack {
                Spacer()
                Button(L10n.cancel(settings.language)) { dismiss() }
                Button(L10n.addEvent(settings.language)) {
                    do {
                        try eventKit.addEvent(
                            title: title.isEmpty ? "MyCal Event" : title,
                            startDate: startTime,
                            endDate: endTime,
                            calendarIdentifier: selectedCalendarID
                        )
                        eventKit.loadEvents(forMonthContaining: date, settings: settings)
                        dismiss()
                    } catch {
                        errorMessage = error.localizedDescription
                    }
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(20)
        .frame(width: 420)
    }
}
