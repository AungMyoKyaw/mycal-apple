import SwiftUI
import MyCalCore

struct WatchTodayView: View {
    @Environment(AppSettings.self) private var settings

    private var todayMM: MyanmarDate { CalendarEngine.myanmarDate(from: Date()) }
    private var sabbath: SabbathStatus { Almanac.sabbathStatus(for: todayMM) }

    var body: some View {
        VStack(spacing: 6) {
            MoonPhaseView(phase: todayMM.moonPhase, size: 32)
            Text(L10n.monthName(todayMM.month, language: settings.language))
                .font(.custom("Noto Sans Myanmar", size: 15).weight(.semibold))
                .foregroundStyle(ThemeTokens.textPrimary)
                .myanmarSafe(lineSpacing: 2)
            Text(L10n.fullMyanmarDateString(todayMM, language: settings.language, numerals: settings.numerals))
                .font(.custom("Noto Sans Myanmar", size: 12))
                .foregroundStyle(ThemeTokens.gold)
                .myanmarSafe(lineSpacing: 2)
            Text("ME \(L10n.formatNumber(todayMM.year, numerals: settings.numerals)) · BE \(L10n.formatNumber(todayMM.buddhistEraYear, numerals: settings.numerals))")
                .font(.system(size: 10))
                .foregroundStyle(ThemeTokens.textSecondary)
            if let badge = sabbath.localized {
                Text(L10n.text(badge, language: settings.language))
                    .font(.custom("Noto Sans Myanmar", size: 10).weight(.semibold))
                    .foregroundStyle(sabbath == .sabbath ? ThemeTokens.gold : ThemeTokens.sabbathEve)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(ThemeTokens.surfaceElevated, in: Capsule())
            }
        }
        .padding(8)
    }
}
