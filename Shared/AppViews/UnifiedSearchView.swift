import SwiftUI
import MyCalCore

public struct UnifiedSearchView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppSettings.self) private var settings

    public let referenceDate: Date
    public let onSelectDate: (Date) -> Void

    @State private var query: String = ""
    @State private var coreResults: [CalendarSearchResult] = []
    @State private var appleEvents: [CalendarEventItem] = []

    private var myanmarNumerals: NumeralStyle {
        settings.language == .myanmar ? .myanmar : .western
    }

    public init(referenceDate: Date, onSelectDate: @escaping (Date) -> Void) {
        self.referenceDate = referenceDate
        self.onSelectDate = onSelectDate
    }

    public var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                searchBar
                    .padding(12)

                Divider()

                if query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    emptyHint
                } else if coreResults.isEmpty && appleEvents.isEmpty {
                    ContentUnavailableView.search(text: query)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    resultsList
                }
            }
            .navigationTitle(settings.language == .myanmar ? "ရှာဖွေရန်" : "Search Calendar")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.cancel(settings.language)) {
                        dismiss()
                    }
                }
            }
        }
        #if os(macOS)
        .frame(minWidth: 480, minHeight: 420)
        #endif
    }

    private var searchBar: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField(
                settings.language == .myanmar
                    ? "ရုံးပိတ်ရက်၊ မြန်မာလ (ဥပမာ တန်ဆောင်မုန်း လပြည့်) သို့မဟုတ် 2026-04-17"
                    : "Holiday, Myanmar date (e.g. Waso Full Moon), or 2026-04-17",
                text: $query
            )
            .textFieldStyle(.plain)
            .onChange(of: query) { _, newValue in
                runSearch(newValue)
            }

            if !query.isEmpty {
                Button {
                    query = ""
                    coreResults = []
                    appleEvents = []
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(ThemeTokens.surface, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(ThemeTokens.border.opacity(0.6), lineWidth: 1)
        )
    }

    private var emptyHint: some View {
        VStack(spacing: 12) {
            Image(systemName: "magnifyingglass.circle.fill")
                .font(.system(size: 32))
                .foregroundStyle(ThemeTokens.indigo)

            Text(settings.language == .myanmar
                ? "ရုံးပိတ်ရက်များ၊ မြန်မာလပြည့်/လကွယ်နေ့များ၊ ကိုယ်ပိုင်မှတ်စုများ နှင့် Apple Calendar ပွဲများကို ရှာဖွေနိုင်ပါသည်။"
                : "Search public holidays, Myanmar lunar dates, personal lunar events, or Apple Calendar events.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
                .myanmarSafe(lineSpacing: 3)

            HStack(spacing: 8) {
                quickChip("Thingyan")
                quickChip("Thadingyut")
                quickChip("လပြည့်")
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func quickChip(_ text: String) -> some View {
        Button(text) {
            query = text
            runSearch(text)
        }
        .buttonStyle(.bordered)
        .controlSize(.small)
    }

    private var resultsList: some View {
        List {
            if !appleEvents.isEmpty {
                Section(settings.language == .myanmar ? "Apple Calendar ပွဲများ" : "Apple Calendar Events") {
                    ForEach(appleEvents) { ev in
                        Button {
                            onSelectDate(ev.startDate)
                            dismiss()
                        } label: {
                            HStack(spacing: 10) {
                                Circle()
                                    .fill(ev.color)
                                    .frame(width: 8, height: 8)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(ev.title)
                                        .font(.subheadline.weight(.medium))
                                        .foregroundStyle(.primary)
                                    Text("\(ev.calendarTitle) · \(ev.startDate.formatted(date: .abbreviated, time: ev.isAllDay ? .omitted : .shortened))")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            if !coreResults.isEmpty {
                Section(settings.language == .myanmar ? "ပြက္ခဒိန် ရလဒ်များ" : "Calendar Results") {
                    ForEach(coreResults) { item in
                        Button {
                            onSelectDate(item.date.toDate())
                            dismiss()
                        } label: {
                            HStack(spacing: 10) {
                                categoryBadge(item.category)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(L10n.text(item.title, language: settings.language))
                                        .font(MyCalTypography.myanmar(size: 13, weight: .semibold))
                                        .foregroundStyle(.primary)
                                        .myanmarSafe(lineSpacing: 2)
                                    Text(L10n.text(item.subtitle, language: settings.language))
                                        .font(MyCalTypography.myanmar(size: 11, weight: .regular))
                                        .foregroundStyle(.secondary)
                                        .myanmarSafe(lineSpacing: 2)
                                }
                                Spacer()
                                Image(systemName: "arrow.up.right")
                                    .font(.caption)
                                    .foregroundStyle(.tertiary)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func categoryBadge(_ category: CalendarSearchCategory) -> some View {
        let (icon, color): (String, Color) = switch category {
        case .holiday: ("flag.fill", ThemeTokens.vermilion)
        case .myanmarDate: ("moon.stars.fill", ThemeTokens.gold)
        case .gregorianDate: ("calendar", ThemeTokens.indigo)
        case .lunarEvent: ("sparkles", ThemeTokens.sabbathEve)
        }
        Image(systemName: icon)
            .font(.caption.weight(.semibold))
            .foregroundStyle(color)
            .frame(width: 24, height: 24)
            .background(color.opacity(0.14), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
    }

    private func runSearch(_ text: String) {
        let year = Calendar.gregorianCivil.component(.year, from: referenceDate)
        coreResults = CalendarSearch.search(
            query: text,
            aroundYear: year,
            lunarEvents: LunarEventStore.shared.events,
            limit: 40
        )
        appleEvents = EventKitManager.shared.searchEvents(matching: text, around: referenceDate)
    }
}
