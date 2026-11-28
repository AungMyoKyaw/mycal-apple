import SwiftUI
import MyCalCore

struct MacDayInspectorView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(EventKitManager.self) private var eventKit
    let selectedDate: Date

    private var mm: MyanmarDate {
        CalendarEngine.myanmarDate(from: selectedDate)
    }

    private var almanac: AlmanacInfo {
        Almanac.info(for: mm)
    }

    private var baydin: BaydinProfile {
        Baydin.profile(for: mm.gregorian)
    }

    private var events: [CalendarEventItem] {
        eventKit.events(on: mm.gregorian)
    }

    private var countdown: (targetYear: Int, akya: GregorianDate, newYearDay: GregorianDate, daysRemaining: Int) {
        ThingyanCalculator.nextThingyanCountdown(from: mm.gregorian)
    }

    private var gregorianDateString: String {
        let fmt = DateFormatter()
        fmt.dateStyle = .full
        return fmt.string(from: selectedDate)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                heroCard
                eventsSection
                almanacSection
                thingyanCard
            }
            .padding(16)
        }
        .background(ThemeTokens.surface)
    }

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                MoonPhaseView(phase: mm.moonPhase, size: 34)
                VStack(alignment: .leading, spacing: 2) {
                    Text(gregorianDateString)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(ThemeTokens.textSecondary)
                    Text(L10n.fullMyanmarDateString(mm, language: settings.language, numerals: settings.numerals))
                        .font(MyCalTypography.screenTitle(myanmar: true))
                        .foregroundStyle(ThemeTokens.textPrimary)
                        .myanmarSafe()
                }
            }

            Text(L10n.yearEraLine(mm, language: settings.language, numerals: settings.numerals))
                .font(MyCalTypography.body(myanmar: true))
                .foregroundStyle(ThemeTokens.textSecondary)
                .myanmarSafe()

            if let badge = almanac.sabbath.localized {
                Text(L10n.text(badge, language: settings.language))
                    .font(MyCalTypography.microBadge)
                    .foregroundStyle(almanac.sabbath == .sabbath ? ThemeTokens.gold : ThemeTokens.sabbathEve)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(
                        (almanac.sabbath == .sabbath ? ThemeTokens.goldSoft : ThemeTokens.sabbathEveSoft),
                        in: Capsule()
                    )
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .liquidGlass(in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var eventsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(L10n.appleEvents(settings.language))
                .font(MyCalTypography.myanmar(size: 11, weight: .semibold))
                .foregroundStyle(ThemeTokens.textTertiary)
                .textCase(.uppercase)
                .myanmarSafe(lineSpacing: 2)

            if eventKit.authorizationStatus != .fullAccess {
                Button(settings.language == .myanmar ? "Apple ပြက္ခဒိန် ချိတ်ဆက်ရန်" : "Connect Apple Calendar") {
                    Task {
                        await eventKit.requestAccessIfNeeded()
                        eventKit.loadEvents(forMonthContaining: selectedDate, settings: settings)
                    }
                }
                .buttonStyle(.bordered)
            } else if events.isEmpty {
                Text(settings.language == .myanmar ? "အစီအစဉ်မရှိပါ" : "No events")
                    .font(MyCalTypography.myanmar(size: 12, weight: .regular))
                    .foregroundStyle(ThemeTokens.textTertiary)
                    .myanmarSafe(lineSpacing: 2)
            } else {
                ForEach(events) { ev in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(ev.title)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(ThemeTokens.textPrimary)
                        Text(ev.calendarTitle)
                            .font(.system(size: 11))
                            .foregroundStyle(ThemeTokens.textSecondary)
                    }
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(ThemeTokens.surfaceElevated, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
            }
        }
    }

    private var almanacSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(L10n.almanacAndBaydin(settings.language))
                .font(MyCalTypography.myanmar(size: 11, weight: .semibold))
                .foregroundStyle(ThemeTokens.textTertiary)
                .textCase(.uppercase)
                .myanmarSafe(lineSpacing: 2)

            VStack(spacing: 8) {
                row("Almanac", L10n.text(almanac.dayQuality, language: settings.language), highlight: almanac.isYatyaza ? ThemeTokens.gold : ThemeTokens.textPrimary)
                Divider().overlay(ThemeTokens.border)
                row("Maharbote", L10n.text(baydin.maharbote, language: settings.language))
                Divider().overlay(ThemeTokens.border)
                row("Chinese Zodiac", L10n.text(baydin.chineseZodiac, language: settings.language))
                Divider().overlay(ThemeTokens.border)
                row("Western Zodiac", L10n.text(baydin.westernZodiac, language: settings.language))
                Divider().overlay(ThemeTokens.border)
                row("Nagahle", L10n.text(almanac.nagahle, language: settings.language))
            }
            .padding(12)
            .background(ThemeTokens.surfaceElevated, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }

    private func row(_ label: String, _ value: String, highlight: Color = ThemeTokens.textPrimary) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 12))
                .foregroundStyle(ThemeTokens.textSecondary)
            Spacer()
            Text(value)
                .font(.custom("Noto Sans Myanmar", size: 12).weight(.medium))
                .foregroundStyle(highlight)
                .myanmarSafe(lineSpacing: 2)
        }
    }

    private var thingyanCard: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("\(settings.language == .myanmar ? "သင်္ကြန်" : "Thingyan") \(L10n.formatNumber(countdown.targetYear, numerals: settings.numerals))")
                .font(.custom("Noto Sans Myanmar", size: 13).weight(.semibold))
                .foregroundStyle(ThemeTokens.vermilion)
                .myanmarSafe(lineSpacing: 2)
            Text("\(L10n.formatNumber(countdown.daysRemaining, numerals: settings.numerals)) days until Akya (\(countdown.akya.month)/\(countdown.akya.day)/\(countdown.akya.year))")
                .font(.system(size: 12))
                .foregroundStyle(ThemeTokens.textSecondary)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ThemeTokens.vermilionSoft, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(ThemeTokens.vermilion.opacity(0.4), lineWidth: 1)
        )
    }
}
