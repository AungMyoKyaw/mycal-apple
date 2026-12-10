import SwiftUI
import MyCalCore

struct MacMonthView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(EventKitManager.self) private var eventKit
    @Binding var displayedMonth: Date
    @Binding var selectedDate: Date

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
        VStack(spacing: 0) {
            weekdayHeader
                .background(ThemeTokens.canvas)
            Divider().overlay(ThemeTokens.border)

            GeometryReader { geo in
                let rowCount = max(currentWeeks.count, 1)
                let rowHeight = max(floor(geo.size.height / CGFloat(rowCount)), 58)

                VStack(spacing: 0) {
                    ForEach(Array(currentWeeks.enumerated()), id: \.offset) { weekIdx, week in
                        HStack(spacing: 0) {
                            ForEach(Array(week.enumerated()), id: \.element.id) { dayIdx, item in
                                let mm = CalendarEngine.myanmarDate(from: item.date)
                                let cal = Calendar.gregorianCivil
                                let appleEvents = settings.overlayAppleEvents ? eventKit.events(on: mm.gregorian) : []
                                MacDayCell(
                                    myanmarDate: mm,
                                    isSelected: cal.isDate(item.date, inSameDayAs: selectedDate),
                                    isToday: cal.isDateInToday(item.date),
                                    isCurrentMonth: item.isCurrentMonth,
                                    appleEvents: appleEvents,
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
                                            .fill(ThemeTokens.border.opacity(0.75))
                                            .frame(width: 1)
                                    }
                                }
                            }
                        }
                        .frame(height: rowHeight)
                        .overlay(alignment: .bottom) {
                            if weekIdx < rowCount - 1 {
                                Rectangle()
                                    .fill(ThemeTokens.border.opacity(0.75))
                                    .frame(height: 1)
                            }
                        }
                    }
                }
                .background(ThemeTokens.surface)
            }

            Divider().overlay(ThemeTokens.border)
            legendBar
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(ThemeTokens.canvas)
        }
        .background(ThemeTokens.surface)
    }

    private var weekdayHeader: some View {
        let shortEN = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"]
        return HStack(spacing: 0) {
            ForEach(0..<7, id: \.self) { idx in
                Text(settings.language == .myanmar ? CalendarEngine.weekdayNames[idx].my : shortEN[idx])
                    .font(settings.language == .myanmar ? MyCalTypography.myanmar(size: 11, weight: .semibold) : .system(size: 10.5, weight: .bold))
                    .foregroundStyle(idx == 0 ? ThemeTokens.vermilion : ThemeTokens.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
            }
        }
    }

    private var legendBar: some View {
        HStack(spacing: 18) {
            legendDot(color: ThemeTokens.accentInk, label: L10n.today(settings.language))
            legendDot(color: ThemeTokens.gold, label: settings.language == .myanmar ? "လပြည့် / ဥပုသ်" : "Full Moon & Sabbath")
            legendDot(color: ThemeTokens.vermilion, label: settings.language == .myanmar ? "ရုံးပိတ်ရက်" : "Public Holiday")
            legendDot(color: ThemeTokens.sabbathEve, label: settings.language == .myanmar ? "အဖိတ်နေ့" : "Sabbath Eve")
            Spacer()
        }
        .font(MyCalTypography.myanmar(size: 11, weight: .medium))
        .foregroundStyle(ThemeTokens.textSecondary)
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
        language: AppLanguage,
        numerals: NumeralStyle
    ) {
        self.myanmarDate = myanmarDate
        self.isSelected = isSelected
        self.isToday = isToday
        self.isCurrentMonth = isCurrentMonth
        self.appleEvents = appleEvents
        self.language = language
        self.numerals = numerals
        self.holidays = Holidays.holidays(for: myanmarDate)
        self.sabbath = Almanac.sabbathStatus(for: myanmarDate)
    }

    private var isFullMoon: Bool {
        myanmarDate.moonPhase == .full
    }

    private var isHolidayOrSunday: Bool {
        !holidays.isEmpty || myanmarDate.weekdayIndex == 0
    }

    private var gregorianColor: Color {
        if isToday { return ThemeTokens.accentInkForeground }
        if isSelected { return ThemeTokens.indigo }
        if !isCurrentMonth { return ThemeTokens.textTertiary }
        if isHolidayOrSunday { return ThemeTokens.vermilion }
        if isFullMoon { return ThemeTokens.gold }
        return ThemeTokens.textPrimary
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
        VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .center) {
                ZStack {
                    if isToday {
                        Circle().fill(ThemeTokens.accentInk)
                    } else if isSelected {
                        Circle().fill(ThemeTokens.indigoSoft)
                    } else if isFullMoon && isCurrentMonth {
                        Circle()
                            .fill(ThemeTokens.goldSoft)
                            .overlay(Circle().stroke(ThemeTokens.gold.opacity(0.35), lineWidth: 1))
                    }

                    Text(String(myanmarDate.gregorian.day))
                        .font(.system(size: 13.5, weight: (isSelected || isToday || isFullMoon) ? .bold : .semibold).monospacedDigit())
                        .foregroundStyle(gregorianColor)
                }
                .frame(width: 26, height: 26)

                Spacer(minLength: 4)

                Text(lunarLine)
                    .font(.custom("Noto Sans Myanmar", size: 10.5).weight((sabbath == .sabbath || isFullMoon) ? .semibold : .medium))
                    .foregroundStyle(
                        !isCurrentMonth ? ThemeTokens.textTertiary :
                        (!holidays.isEmpty ? ThemeTokens.vermilion :
                        ((sabbath == .sabbath || isFullMoon) ? ThemeTokens.gold : ThemeTokens.textSecondary))
                    )
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .myanmarSafe(lineSpacing: 1)
            }

            if isCurrentMonth {
                if let firstHoliday = holidays.first {
                    Text(L10n.text(firstHoliday.title, language: language))
                        .font(MyCalTypography.microBadge)
                        .foregroundStyle(ThemeTokens.vermilion)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(ThemeTokens.vermilionSoft, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                        .lineLimit(1)
                } else if isFullMoon {
                    Text(language == .myanmar ? "\(L10n.monthName(myanmarDate.month, language: .myanmar))လပြည့်" : "Full Moon · \(L10n.monthName(myanmarDate.month, language: .english))")
                        .font(MyCalTypography.microBadge)
                        .foregroundStyle(ThemeTokens.gold)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(ThemeTokens.goldSoft, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                        .lineLimit(1)
                } else if sabbath == .sabbath {
                    Text(L10n.sabbathBadge(.sabbath, language: language))
                        .font(MyCalTypography.microBadge)
                        .foregroundStyle(ThemeTokens.gold)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(ThemeTokens.goldSoft, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                        .lineLimit(1)
                }

                if !appleEvents.isEmpty {
                    HStack(spacing: 4) {
                        ForEach(appleEvents.prefix(3)) { ev in
                            Circle()
                                .fill(ev.color)
                                .frame(width: 5, height: 5)
                        }
                        if appleEvents.count > 3 {
                            Text("+\(appleEvents.count - 3)")
                                .font(.system(size: 9, weight: .semibold))
                                .foregroundStyle(ThemeTokens.textSecondary)
                        }
                    }
                    .padding(.top, 1)
                }
            }

            Spacer(minLength: 0)
        }
        .padding(9)
        .background(
            isSelected ? ThemeTokens.indigoSoft.opacity(0.45) :
            (isCurrentMonth ? ThemeTokens.surface : ThemeTokens.canvas)
        )
        .opacity(isCurrentMonth ? 1.0 : 0.45)
    }
}
