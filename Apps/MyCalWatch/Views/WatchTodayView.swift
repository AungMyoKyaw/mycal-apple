import SwiftUI
import MyCalCore

struct WatchTodayView: View {
    @Environment(AppSettings.self) private var settings

    private var todayMM: MyanmarDate { CalendarEngine.myanmarDate(from: Date()) }
    private var almanac: AlmanacInfo { Almanac.info(for: todayMM) }

    var body: some View {
        VStack(spacing: 6) {
            MoonPhaseView(phase: todayMM.moonPhase, size: 34)
            Text(L10n.fullMyanmarDateString(todayMM, language: settings.language, numerals: settings.numerals))
                .font(MyCalTypography.myanmar(size: 14, weight: .bold))
                .foregroundStyle(ThemeTokens.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .myanmarSafe(lineSpacing: 2)
            Text("ME \(L10n.formatNumber(todayMM.year, numerals: settings.numerals)) · BE \(L10n.formatNumber(todayMM.buddhistEraYear, numerals: settings.numerals))")
                .font(MyCalTypography.myanmar(size: 10, weight: .medium))
                .foregroundStyle(ThemeTokens.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .myanmarSafe(lineSpacing: 1)

            if let badge = almanac.sabbath.localized {
                Text(L10n.text(badge, language: settings.language))
                    .font(.custom("Noto Sans Myanmar", size: 10).weight(.semibold))
                    .foregroundStyle(almanac.sabbath == .sabbath ? ThemeTokens.gold : ThemeTokens.sabbathEve)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 3)
                    .background(ThemeTokens.goldSoft, in: Capsule())
            } else if almanac.isYatyaza {
                Text(L10n.text(almanac.dayQuality, language: settings.language))
                    .font(.custom("Noto Sans Myanmar", size: 10).weight(.semibold))
                    .foregroundStyle(ThemeTokens.gold)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 3)
                    .background(ThemeTokens.goldSoft, in: Capsule())
            }
        }
        .padding(8)
    }
}
