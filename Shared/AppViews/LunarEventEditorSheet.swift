import SwiftUI
import MyCalCore

public struct LunarEventEditorSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppSettings.self) private var settings

    private let existingEvent: LunarEvent?

    @State private var title: String
    @State private var notes: String
    @State private var myanmarMonth: MyanmarMonthKind
    @State private var moonPhase: MoonPhase
    @State private var fortnightDay: Int
    @State private var reminderEnabled: Bool

    public init(initialDate: Date, existingEvent: LunarEvent? = nil) {
        self.existingEvent = existingEvent
        let mm = CalendarEngine.myanmarDate(from: initialDate)
        _title = State(initialValue: existingEvent?.title ?? "")
        _notes = State(initialValue: existingEvent?.notes ?? "")
        _myanmarMonth = State(initialValue: existingEvent?.myanmarMonth ?? mm.month)
        _moonPhase = State(initialValue: existingEvent?.moonPhase ?? mm.moonPhase)
        _fortnightDay = State(initialValue: existingEvent?.fortnightDay ?? mm.fortnightDay)
        _reminderEnabled = State(initialValue: existingEvent?.reminderEnabled ?? true)
    }

    private var selectableMonths: [MyanmarMonthKind] {
        MyanmarMonthKind.allCases.filter { $0 != .firstWaso && $0 != .secondWaso }
    }

    public var body: some View {
        NavigationStack {
            Form {
                Section(settings.language == .myanmar ? "အချက်အလက်" : "Event Details") {
                    TextField(
                        settings.language == .myanmar ? "ခေါင်းစဉ် (ဥပမာ မွေးနေ့ / အလှူ)" : "Title (e.g. Birthday, Donation)",
                        text: $title
                    )

                    Picker(settings.language == .myanmar ? "မြန်မာလ" : "Myanmar Month", selection: $myanmarMonth) {
                        ForEach(selectableMonths, id: \.self) { m in
                            Text(L10n.monthName(m, language: settings.language)).tag(m)
                        }
                    }

                    Picker(settings.language == .myanmar ? "လဆန်း/လဆုတ်" : "Moon Phase", selection: $moonPhase) {
                        ForEach(MoonPhase.allCases, id: \.self) { phase in
                            Text(L10n.moonPhase(phase, language: settings.language)).tag(phase)
                        }
                    }

                    if moonPhase == .waxing || moonPhase == .waning {
                        Stepper(value: $fortnightDay, in: 1...14) {
                            let dayText = L10n.formatNumber(fortnightDay, numerals: settings.numerals)
                            Text(settings.language == .myanmar ? "ရက်: \(dayText) ရက်" : "Day: \(dayText)")
                        }
                    }
                }

                Section(settings.language == .myanmar ? "မှတ်စု နှင့် သတိပေးချက်" : "Notes & Reminder") {
                    TextField(
                        settings.language == .myanmar ? "မှတ်စု (Optional)" : "Notes (optional)",
                        text: $notes,
                        axis: .vertical
                    )
                    .lineLimit(2...4)

                    Toggle(
                        settings.language == .myanmar ? "နှစ်စဉ် သတိပေးချက်" : "Annual Lunar Reminder",
                        isOn: $reminderEnabled
                    )
                }

                if let existingEvent {
                    Section {
                        Button(role: .destructive) {
                            LunarEventStore.shared.delete(id: existingEvent.id)
                            dismiss()
                        } label: {
                            Text(settings.language == .myanmar ? "ဖျက်ရန်" : "Delete Lunar Event")
                                .frame(maxWidth: .infinity)
                        }
                    }
                }
            }
            .formStyle(.grouped)
            .navigationTitle(
                existingEvent == nil
                    ? (settings.language == .myanmar ? "မြန်မာရက်ပွဲ ထည့်ရန်" : "New Lunar Event")
                    : (settings.language == .myanmar ? "ပြင်ဆင်ရန်" : "Edit Lunar Event")
            )
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.cancel(settings.language)) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(settings.language == .myanmar ? "သိမ်းရန်" : "Save") {
                        save()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        #if os(macOS)
        .frame(minWidth: 420, minHeight: 340)
        #endif
    }

    private func save() {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let event = LunarEvent(
            id: existingEvent?.id ?? UUID(),
            title: trimmed,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines),
            myanmarMonth: myanmarMonth,
            moonPhase: moonPhase,
            fortnightDay: fortnightDay,
            isAnnualLunar: true,
            reminderEnabled: reminderEnabled
        )
        if existingEvent != nil {
            LunarEventStore.shared.update(event)
        } else {
            LunarEventStore.shared.add(event)
        }
        dismiss()
    }
}
