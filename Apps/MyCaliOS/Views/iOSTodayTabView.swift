import SwiftUI
import MyCalCore

struct iOSTodayTabView: View {
    @Environment(AppSettings.self) private var settings

    private var todayMM: MyanmarDate { CalendarEngine.myanmarDate(from: Date()) }
    private var almanac: AlmanacInfo { Almanac.info(for: todayMM) }
    private var baydin: BaydinProfile { Baydin.profile(for: todayMM.gregorian) }
    private var countdown: (targetYear: Int, akya: GregorianDate, newYearDay: GregorianDate, daysRemaining: Int) {
        ThingyanCalculator.nextThingyanCountdown(from: todayMM.gregorian)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(L10n.today(settings.language))
                    .font(MyCalTypography.displayHero(myanmar: settings.language == .myanmar))
                    .foregroundStyle(ThemeTokens.textPrimary)

                VStack(spacing: 10) {
                    MoonPhaseView(phase: todayMM.moonPhase, size: 54)
                    Text(L10n.fullMyanmarDateString(todayMM, language: settings.language, numerals: settings.numerals))
                        .font(MyCalTypography.screenTitle(myanmar: true))
                        .foregroundStyle(ThemeTokens.textPrimary)
                        .myanmarSafe()
                    Text(L10n.yearEraLine(todayMM, language: settings.language, numerals: settings.numerals))
                        .font(MyCalTypography.body(myanmar: true))
                        .foregroundStyle(ThemeTokens.gold)
                        .myanmarSafe()
                    Text(todayMM.isBigWatat ? (settings.language == .myanmar ? "ဝါကြီးထပ်နှစ်" : "Big Watat") : (todayMM.isWatatYear ? (settings.language == .myanmar ? "ဝါငယ်ထပ်နှစ်" : "Small Watat") : (settings.language == .myanmar ? "သာမန်နှစ်" : "Common Year")))
                        .font(MyCalTypography.microBadge)
                        .foregroundStyle(ThemeTokens.indigo)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(ThemeTokens.indigoSoft, in: Capsule())
                }
                .padding(20)
                .frame(maxWidth: .infinity)
                .liquidGlass(in: RoundedRectangle(cornerRadius: 20, style: .continuous))

                VStack(alignment: .leading, spacing: 6) {
                    Text("\(L10n.thingyanCountdown(settings.language)) · \(L10n.formatNumber(countdown.targetYear, numerals: settings.numerals))")
                        .font(MyCalTypography.cardHeading(myanmar: true))
                        .foregroundStyle(ThemeTokens.vermilion)
                    Text("\(L10n.formatNumber(countdown.daysRemaining, numerals: settings.numerals)) days to Akya (\(countdown.akya.month)/\(countdown.akya.day)/\(countdown.akya.year))")
                        .font(MyCalTypography.myanmar(size: 13, weight: .regular))
                        .foregroundStyle(ThemeTokens.textSecondary)
                        .myanmarSafe(lineSpacing: 2)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(ThemeTokens.vermilionSoft, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(ThemeTokens.vermilion.opacity(0.4), lineWidth: 1))

                let upcoming = Almanac.upcomingSabbathAndHolidays(from: todayMM.gregorian, limit: 3)
                VStack(alignment: .leading, spacing: 8) {
                    Text(L10n.upcomingSabbath(settings.language))
                        .font(MyCalTypography.myanmar(size: 11, weight: .semibold))
                        .foregroundStyle(ThemeTokens.textTertiary)
                        .textCase(.uppercase)
                        .myanmarSafe(lineSpacing: 2)
                    ForEach(upcoming) { item in
                        HStack {
                            Circle()
                                .fill(item.kind == .holiday ? ThemeTokens.vermilion : (item.kind == .sabbathEve ? ThemeTokens.sabbathEve : ThemeTokens.gold))
                                .frame(width: 8, height: 8)
                            Text(L10n.text(item.title, language: settings.language))
                                .font(.custom("Noto Sans Myanmar", size: 13).weight(.medium))
                                .myanmarSafe(lineSpacing: 2)
                            Spacer()
                            Text("\(item.date.month)/\(item.date.day)")
                                .font(.system(size: 12))
                                .foregroundStyle(ThemeTokens.textSecondary)
                        }
                        .padding(12)
                        .background(ThemeTokens.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                }

                HStack(spacing: 10) {
                    pill(L10n.text(almanac.dayQuality, language: settings.language), ThemeTokens.gold)
                    pill(L10n.text(baydin.maharbote, language: settings.language), ThemeTokens.indigo)
                    pill(L10n.text(baydin.myanmarAnimal, language: settings.language), ThemeTokens.sabbathEve)
                }
            }
            .padding(16)
        }
        .background(ThemeTokens.canvas)
    }

    private func pill(_ text: String, _ color: Color) -> some View {
        Text(text)
            .font(.custom("Noto Sans Myanmar", size: 12).weight(.medium))
            .foregroundStyle(color)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity)
            .background(ThemeTokens.surfaceElevated, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .myanmarSafe(lineSpacing: 2)
    }
}
