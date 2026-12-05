import SwiftUI
import MyCalCore

struct MacMonthView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(EventKitManager.self) private var eventKit
    @Binding var displayedMonth: Date
    @Binding var selectedDate: Date

    private let lunarStore = LunarEventStore.shared

    private var myanmarNumerals: NumeralStyle {
        settings.language == .myanmar ? .myanmar : .western
    }

    private var gridDays: [CalendarEngine.MonthGridDay] {
        CalendarEngine.monthGrid(containing: displayedMonth)
    }

    private var weeks: [[CalendarEngine.MonthGridDay]] {
        let days = gridDays
        return stride(from: 0, to: days.count, by: 7).map { idx in
            Array(days[idx..<min(idx + 7, days.count)])
        }
    }

    var body: some View {
        let currentWeeks = weeks
        VStack(spacing: 10) {
            weekdayHeader

            GeometryReader { geo in
                let rowCount = max(currentWeeks.count, 1)
                let rowHeight = max(floor(geo.size.height / CGFloat(rowCount)), 56)

                VStack(spacing: 0) {
                    ForEach(Array(currentWeeks.enumerated()), id: \.offset) { weekIdx, week in
                        HStack(spacing: 0) {
                            ForEach(Array(week.enumerated()), id: \.element.id) { dayIdx, item in
                                let mm = CalendarEngine.myanmarDate(from: item.date)
                                let cal = Calendar.gregorianCivil
                                let appleEvents = eventKit.events(on: mm.gregorian)
                                let lunarEvents = lunarStore.events(matching: mm)
                                MacDayCell(
                                    myanmarDate: mm,
                                    isSelected: cal.isDate(item.date, inSameDayAs: selectedDate),
                                    isToday: cal.isDateInToday(item.date),
                                    isCurrentMonth: item.isCurrentMonth,
                                    appleEvents: appleEvents,
                                    lunarEvents: lunarEvents,
                                    language: settings.language,
                                    numerals: myanmarNumerals
                                )
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    selectedDate = item.date
                                    if !item.isCurrentMonth {
                                        displayedMonth = item.date
                                    }
                                }
                                .overlay(alignment: .trailing) {
                                    if dayIdx < 6 {
                                        Rectangle()
                                            .fill(Color(nsColor: .separatorColor).opacity(0.35))
                                            .frame(width: 1)
                                    }
                                }
                            }
                        }
                        .frame(height: rowHeight)
                        .overlay(alignment: .bottom) {
                            if weekIdx < rowCount - 1 {
                                Rectangle()
                                    .fill(Color(nsColor: .separatorColor).opacity(0.35))
                                    .frame(height: 1)
                            }
                        }
                    }
                }
                .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(Color(nsColor: .separatorColor).opacity(0.45), lineWidth: 1)
                )
            }

            legendBar
        }
        .padding(16)
    }

    private var weekdayHeader: some View {
        let shortEN = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
        return HStack(spacing: 0) {
            ForEach(0..<7, id: \.self) { idx in
                Text(settings.language == .myanmar ? CalendarEngine.weekdayNames[idx].my : shortEN[idx])
                    .font(settings.language == .myanmar ? MyCalTypography.myanmar(size: 11, weight: .semibold) : .system(size: 11, weight: .semibold))
                    .foregroundStyle(idx == 0 ? ThemeTokens.vermilion : .secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 8)
            }
        }
    }

    private var legendBar: some View {
        HStack(spacing: 18) {
            legendDot(color: ThemeTokens.gold, label: settings.language == .myanmar ? "လပြည့် / ဥပုသ်" : "Full Moon / Sabbath")
            legendDot(color: ThemeTokens.vermilion, label: settings.language == .myanmar ? "ရုံးပိတ်ရက်" : "Public Holiday")
            legendDot(color: ThemeTokens.sabbathEve, label: settings.language == .myanmar ? "အဖိတ်နေ့" : "Sabbath Eve")
            Spacer()
        }
        .font(MyCalTypography.myanmar(size: 11, weight: .medium))
        .foregroundStyle(.secondary)
    }

    private func legendDot(color: Color, label: String) -> some View {
        HStack(spacing: 6) {
            Circle().fill(color).frame(width: 7, height: 7)
            Text(label).myanmarSafe(lineSpacing: 2)
        }
    }
}

private struct MacDayCell: View {
    let myanmarDate: MyanmarDate
    let isSelected: Bool
    let isToday: Bool
    let isCurrentMonth: Bool
    let appleEvents: [CalendarEventItem]
    let lunarEvents: [LunarEvent]
    let language: AppLanguage
    let numerals: NumeralStyle

    private let holidays: [MyanmarHoliday]
    private let sabbath: SabbathStatus

    init(
        myanmarDate: MyanmarDate,
        isSelected: Bool,
        isToday: Bool,
        isCurrentMonth: Bool,
        appleEvents: [CalendarEventItem],
        lunarEvents: [LunarEvent],
        language: AppLanguage,
        numerals: NumeralStyle
    ) {
        self.myanmarDate = myanmarDate
        self.isSelected = isSelected
        self.isToday = isToday
        self.isCurrentMonth = isCurrentMonth
        self.appleEvents = appleEvents
        self.lunarEvents = lunarEvents
        self.language = language
        self.numerals = numerals
        self.holidays = Holidays.holidays(for: myanmarDate)
        self.sabbath = Almanac.sabbathStatus(for: myanmarDate)
    }

    private var isHolidayOrSunday: Bool {
        !holidays.isEmpty || myanmarDate.weekdayIndex == 0
    }

    private var gregorianColor: Color {
        if isSelected { return .white }
        if !isCurrentMonth { return .secondary }
        if isToday { return ThemeTokens.indigo }
        if isHolidayOrSunday { return ThemeTokens.vermilion }
        return .primary
    }

    private var lunarLine: String {
        switch myanmarDate.moonPhase {
        case .full:
            return L10n.moonPhase(.full, language: language)
        case .new:
            return L10n.moonPhase(.new, language: language)
        case .waxing:
            let prefix = language == .myanmar ? "ဆန်း" : "Wax"
            return "\(prefix) \(L10n.formatNumber(myanmarDate.fortnightDay, numerals: numerals))"
        case .waning:
            let prefix = language == .myanmar ? "ဆုတ်" : "Wan"
            return "\(prefix) \(L10n.formatNumber(myanmarDate.fortnightDay, numerals: numerals))"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(alignment: .center) {
                ZStack {
                    if isSelected {
                        Circle().fill(ThemeTokens.indigo)
                    } else if isToday {
                        Circle().stroke(ThemeTokens.indigo, lineWidth: 1.5)
                    }

                    Text(String(myanmarDate.gregorian.day))
                        .font(.system(size: 13, weight: (isSelected || isToday) ? .semibold : .medium).monospacedDigit())
                        .foregroundStyle(gregorianColor)
                }
                .frame(width: 24, height: 24)

                Spacer(minLength: 2)

                if myanmarDate.moonPhase == .full || myanmarDate.moonPhase == .new || sabbath == .sabbath {
                    MoonPhaseView(phase: myanmarDate.moonPhase, size: 11)
                }
            }

            if isCurrentMonth {
                Text(lunarLine)
                    .font(.custom("Noto Sans Myanmar", size: 10.5).weight(.medium))
                    .foregroundStyle(
                        !holidays.isEmpty ? ThemeTokens.vermilion :
                        (sabbath == .sabbath ? ThemeTokens.gold : .secondary)
                    )
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .myanmarSafe(lineSpacing: 1)

                if let firstHoliday = holidays.first {
                    Text(L10n.text(firstHoliday.title, language: language))
                        .font(MyCalTypography.microBadge)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(ThemeTokens.vermilion, in: Capsule())
                        .lineLimit(1)
                } else if sabbath == .sabbath {
                    Text(L10n.sabbathBadge(.sabbath, language: language))
                        .font(MyCalTypography.microBadge)
                        .foregroundStyle(ThemeTokens.gold)
                        .lineLimit(1)
                } else if sabbath == .sabbathEve {
                    Text(L10n.sabbathBadge(.sabbathEve, language: language))
                        .font(MyCalTypography.microBadge)
                        .foregroundStyle(ThemeTokens.sabbathEve)
                        .lineLimit(1)
                }

                if !appleEvents.isEmpty || !lunarEvents.isEmpty {
                    HStack(spacing: 3) {
                        ForEach(appleEvents.prefix(3)) { ev in
                            Circle()
                                .fill(ev.color)
                                .frame(width: 5, height: 5)
                        }
                        if !lunarEvents.isEmpty {
                            Image(systemName: "sparkle")
                                .font(.system(size: 7, weight: .bold))
                                .foregroundStyle(ThemeTokens.gold)
                        }
                        if appleEvents.count > 3 {
                            Text("+\(appleEvents.count - 3)")
                                .font(.system(size: 8, weight: .medium))
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.top, 1)
                }
            }

            Spacer(minLength: 0)
        }
        .padding(7)
        .background(isSelected ? ThemeTokens.indigo.opacity(0.08) : Color.clear)
        .opacity(isCurrentMonth ? 1.0 : 0.4)
    }
}
