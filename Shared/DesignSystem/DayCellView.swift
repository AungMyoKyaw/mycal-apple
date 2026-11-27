import SwiftUI
import MyCalCore

public struct DayCellView: View {
    public let myanmarDate: MyanmarDate
    public let isSelected: Bool
    public let isToday: Bool
    public let isCurrentMonth: Bool
    public let eventDotCount: Int
    public let language: AppLanguage
    public let numerals: NumeralStyle
    public let compact: Bool

    public init(
        myanmarDate: MyanmarDate,
        isSelected: Bool,
        isToday: Bool,
        isCurrentMonth: Bool,
        eventDotCount: Int = 0,
        language: AppLanguage,
        numerals: NumeralStyle,
        compact: Bool = false
    ) {
        self.myanmarDate = myanmarDate
        self.isSelected = isSelected
        self.isToday = isToday
        self.isCurrentMonth = isCurrentMonth
        self.eventDotCount = eventDotCount
        self.language = language
        self.numerals = numerals
        self.compact = compact
    }

    private var holidays: [MyanmarHoliday] {
        Holidays.holidays(for: myanmarDate)
    }

    private var sabbath: SabbathStatus {
        Almanac.sabbathStatus(for: myanmarDate)
    }

    private var isHolidayOrSunday: Bool {
        !holidays.isEmpty || myanmarDate.weekdayIndex == 0
    }

    private var cellBackground: Color {
        if !holidays.isEmpty {
            return ThemeTokens.vermilionSoft
        }
        if isSelected || isToday {
            return ThemeTokens.indigoSoft
        }
        if sabbath == .sabbath {
            return ThemeTokens.goldSoft
        }
        return ThemeTokens.surface
    }

    private var cellBorder: Color {
        if isSelected || isToday {
            return ThemeTokens.indigo
        }
        if !holidays.isEmpty {
            return ThemeTokens.vermilion.opacity(0.65)
        }
        if sabbath == .sabbath {
            return ThemeTokens.gold.opacity(0.55)
        }
        return ThemeTokens.border.opacity(0.5)
    }

    private var gregorianColor: Color {
        if !isCurrentMonth {
            return ThemeTokens.textTertiary
        }
        if isSelected || isToday {
            return ThemeTokens.indigo
        }
        if isHolidayOrSunday {
            return ThemeTokens.vermilion
        }
        return ThemeTokens.textPrimary
    }

    private var myanmarLine: String {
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

    public var body: some View {
        VStack(alignment: .leading, spacing: compact ? 2 : 4) {
            HStack(alignment: .top) {
                Text(L10n.formatNumber(myanmarDate.gregorian.day, numerals: numerals))
                    .font(
                        numerals == .myanmar
                        ? .custom("Noto Sans Myanmar", size: compact ? 13 : 14).weight(.semibold)
                        : (compact ? .system(size: 13, weight: .semibold).monospacedDigit() : MyCalTypography.cellGregorian)
                    )
                    .foregroundStyle(gregorianColor)
                Spacer(minLength: 2)
                if myanmarDate.moonPhase == .full || myanmarDate.moonPhase == .new || sabbath == .sabbath {
                    MoonPhaseView(phase: myanmarDate.moonPhase, size: compact ? 10 : 12)
                }
            }

            if isCurrentMonth {
                Text(myanmarLine)
                    .font(MyCalTypography.cellMyanmar)
                    .foregroundStyle(
                        !holidays.isEmpty ? ThemeTokens.vermilion :
                        (sabbath == .sabbath ? ThemeTokens.gold : ThemeTokens.textSecondary)
                    )
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                    .myanmarSafe(lineSpacing: 2)

                if !compact {
                    if let firstHoliday = holidays.first {
                        Text(language == .myanmar ? firstHoliday.title.my : firstHoliday.title.en)
                            .font(MyCalTypography.microBadge)
                            .foregroundStyle(.white)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 1)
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
                }
            }

            Spacer(minLength: 0)

            if eventDotCount > 0 && isCurrentMonth {
                HStack(spacing: 3) {
                    ForEach(0..<min(eventDotCount, 3), id: \.self) { _ in
                        Circle()
                            .fill(ThemeTokens.indigo)
                            .frame(width: 4, height: 4)
                    }
                }
            }
        }
        .padding(compact ? 5 : 8)
        .frame(maxWidth: .infinity, minHeight: compact ? 50 : 72, alignment: .topLeading)
        .background(isCurrentMonth ? cellBackground : ThemeTokens.canvas.opacity(0.5), in: RoundedRectangle(cornerRadius: compact ? 8 : 10, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: compact ? 8 : 10, style: .continuous)
                .stroke(cellBorder, lineWidth: (isSelected || isToday) ? 1.5 : 1)
        )
        .opacity(isCurrentMonth ? 1.0 : 0.45)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    private var accessibilityText: String {
        var parts = [
            "\(myanmarDate.gregorian.month)/\(myanmarDate.gregorian.day)/\(myanmarDate.gregorian.year)",
            L10n.fullMyanmarDateString(myanmarDate, language: language, numerals: numerals)
        ]
        if let sabbathLabel = sabbath.localized {
            parts.append(L10n.text(sabbathLabel, language: language))
        }
        if let holiday = holidays.first {
            parts.append(L10n.text(holiday.title, language: language))
        }
        return parts.joined(separator: ", ")
    }
}
