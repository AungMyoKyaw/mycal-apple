import SwiftUI
import MyCalCore

struct iOSCalendarTabView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(EventKitManager.self) private var eventKit

    @State private var displayedMonth = Date()
    @State private var selectedDate = Date()
    @State private var showQuickAdd = false

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)

    private var gridDays: [CalendarEngine.MonthGridDay] {
        CalendarEngine.monthGrid(containing: displayedMonth)
    }

    private var selectedMM: MyanmarDate {
        CalendarEngine.myanmarDate(from: selectedDate)
    }

    private var monthHeaderTitle: String {
        let fmt = DateFormatter()
        fmt.dateFormat = "MMMM yyyy"
        return fmt.string(from: displayedMonth)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                headerBar
                weekdayHeader
                LazyVGrid(columns: columns, spacing: 6) {
                    ForEach(gridDays) { item in
                        let mm = CalendarEngine.myanmarDate(from: item.date)
                        let cal = Calendar.gregorianCivil
                        DayCellView(
                            myanmarDate: mm,
                            isSelected: cal.isDate(item.date, inSameDayAs: selectedDate),
                            isToday: cal.isDateInToday(item.date),
                            isCurrentMonth: item.isCurrentMonth,
                            eventDotCount: eventKit.events(on: mm.gregorian).count,
                            language: settings.language,
                            numerals: settings.numerals,
                            compact: true
                        )
                        .onTapGesture { selectedDate = item.date }
                    }
                }
                selectedDayDetailCard
            }
            .padding(16)
        }
        .background(ThemeTokens.canvas)
        .sheet(isPresented: $showQuickAdd) {
            iOSQuickAddSheet(initialDate: selectedDate)
                .environment(settings)
                .environment(eventKit)
        }
        .onChange(of: displayedMonth) { _, newValue in
            eventKit.loadEvents(forMonthContaining: newValue, settings: settings)
        }
    }

    private var headerBar: some View {
        let mm = CalendarEngine.myanmarDate(from: displayedMonth)
        return HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                Text(monthHeaderTitle)
                    .font(MyCalTypography.screenTitle())
                    .foregroundStyle(ThemeTokens.textPrimary)
                Text("\(L10n.monthName(mm.month, language: settings.language)) \(L10n.formatNumber(mm.year, numerals: settings.numerals)) · BE \(L10n.formatNumber(mm.buddhistEraYear, numerals: settings.numerals))")
                    .font(.custom("Noto Sans Myanmar", size: 12).weight(.medium))
                    .foregroundStyle(ThemeTokens.gold)
                    .myanmarSafe(lineSpacing: 2)
            }
            Spacer()
            HStack(spacing: 4) {
                Button {
                    if let prev = Calendar.gregorianCivil.date(byAdding: .month, value: -1, to: displayedMonth) {
                        displayedMonth = prev
                    }
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 12, weight: .semibold))
                        .frame(width: 28, height: 28)
                        .background(ThemeTokens.surfaceElevated, in: Circle())
                }
                Button {
                    if let next = Calendar.gregorianCivil.date(byAdding: .month, value: 1, to: displayedMonth) {
                        displayedMonth = next
                    }
                } label: {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .frame(width: 28, height: 28)
                        .background(ThemeTokens.surfaceElevated, in: Circle())
                }
            }
            Button(L10n.today(settings.language)) {
                let now = Date()
                displayedMonth = now
                selectedDate = now
            }
            .font(MyCalTypography.myanmar(size: 12, weight: .semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(ThemeTokens.surfaceElevated, in: Capsule())

            Button {
                showQuickAdd = true
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 32, height: 32)
                    .background(ThemeTokens.indigo, in: Circle())
            }
        }
    }

    private var weekdayHeader: some View {
        let short = ["S", "M", "T", "W", "T", "F", "S"]
        return LazyVGrid(columns: columns, spacing: 6) {
            ForEach(0..<7, id: \.self) { idx in
                Text(short[idx])
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(idx == 0 ? ThemeTokens.vermilion : ThemeTokens.textTertiary)
            }
        }
    }

    private var selectedDayDetailCard: some View {
        let almanac = Almanac.info(for: selectedMM)
        let events = eventKit.events(on: selectedMM.gregorian)
        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                MoonPhaseView(phase: selectedMM.moonPhase, size: 28)
                VStack(alignment: .leading, spacing: 2) {
                    Text(L10n.fullMyanmarDateString(selectedMM, language: settings.language, numerals: settings.numerals))
                        .font(MyCalTypography.cardHeading(myanmar: true))
                        .foregroundStyle(ThemeTokens.textPrimary)
                        .myanmarSafe(lineSpacing: 3)
                    Text(L10n.text(almanac.dayQuality, language: settings.language))
                        .font(.custom("Noto Sans Myanmar", size: 12))
                        .foregroundStyle(ThemeTokens.textSecondary)
                }
                Spacer()
                if let badge = almanac.sabbath.localized {
                    Text(L10n.text(badge, language: settings.language))
                        .font(MyCalTypography.microBadge)
                        .foregroundStyle(almanac.sabbath == .sabbath ? ThemeTokens.gold : ThemeTokens.sabbathEve)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(almanac.sabbath == .sabbath ? ThemeTokens.goldSoft : ThemeTokens.sabbathEveSoft, in: Capsule())
                }
            }

            if !events.isEmpty {
                Divider().overlay(ThemeTokens.border)
                ForEach(events) { ev in
                    HStack {
                        RoundedRectangle(cornerRadius: 2).fill(ThemeTokens.indigo).frame(width: 3, height: 24)
                        VStack(alignment: .leading) {
                            Text(ev.title).font(.system(size: 13, weight: .semibold))
                            Text(ev.calendarTitle).font(.system(size: 11)).foregroundStyle(ThemeTokens.textSecondary)
                        }
                    }
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .liquidGlass(in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
