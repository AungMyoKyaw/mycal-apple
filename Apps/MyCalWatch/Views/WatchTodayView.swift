import SwiftUI
import MyCalCore

struct WatchTodayView: View {
    @Environment(AppSettings.self) private var settings

    private var todayMM: MyanmarDate { CalendarEngine.myanmarDate(from: Date()) }
    private var sabbath: SabbathStatus { Almanac.sabbathStatus(for: todayMM) }
    private var lunarEvents: [LunarEvent] { LunarEventStore.shared.events(matching: todayMM) }

    var body: some View {
        VStack(spacing: 6) {
            MoonPhaseView(phase: todayMM.moonPhase, size: 32)
            Text(L10n.monthName(todayMM.month, language: settings.language))
                .font(MyCalTypography.myanmar(size: 15, weight: .semibold))
                .foregroundStyle(ThemeTokens.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .myanmarSafe(lineSpacing: 2)
            Text(L10n.fullMyanmarDateString(todayMM, language: settings.language, numerals: settings.numerals))
                .font(MyCalTypography.myanmar(size: 12, weight: .medium))
                .foregroundStyle(ThemeTokens.gold)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .myanmarSafe(lineSpacing: 2)
            Text("ME \(L10n.formatNumber(todayMM.year, numerals: settings.numerals)) · BE \(L10n.formatNumber(todayMM.buddhistEraYear, numerals: settings.numerals))")
                .font(MyCalTypography.myanmar(size: 10, weight: .medium))
                .foregroundStyle(ThemeTokens.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .myanmarSafe(lineSpacing: 2)
            if let badge = sabbath.localized {
                Text(L10n.text(badge, language: settings.language))
                    .font(.custom("Noto Sans Myanmar", size: 10).weight(.semibold))
                    .foregroundStyle(sabbath == .sabbath ? ThemeTokens.gold : ThemeTokens.sabbathEve)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(ThemeTokens.surfaceElevated, in: Capsule())
            }
            if let firstLunar = lunarEvents.first {
                Label(firstLunar.title, systemImage: "sparkle")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(ThemeTokens.gold)
                    .lineLimit(1)
            }
        }
        .padding(8)
    }
}
