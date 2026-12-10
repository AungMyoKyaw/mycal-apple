import SwiftUI
import MyCalCore

struct iOSTodayTabView: View {
    @Environment(AppSettings.self) private var settings

    var onSelectDate: ((Date) -> Void)? = nil

    private static let gregorianHeaderFormatter: DateFormatter = {
        let fmt = DateFormatter()
        fmt.dateFormat = "EEEE, MMMM d"
        return fmt
    }()

    private var myanmarNumerals: NumeralStyle {
        settings.language == .myanmar ? .myanmar : .western
    }

    private var todayMM: MyanmarDate { CalendarEngine.myanmarDate(from: Date()) }
    private var almanac: AlmanacInfo { Almanac.info(for: todayMM) }
    private var baydin: BaydinProfile { Baydin.profile(for: todayMM.gregorian) }
    private var countdown: (targetYear: Int, akya: GregorianDate, newYearDay: GregorianDate, daysRemaining: Int) {
        ThingyanCalculator.nextThingyanCountdown(from: todayMM.gregorian)
    }

    private var nextSabbathInfo: (item: Almanac.UpcomingEvent, daysRemaining: Int)? {
        let upcoming = Almanac.upcomingSabbathAndHolidays(from: todayMM.gregorian, limit: 6)
        guard let next = upcoming.first(where: { $0.kind == .sabbath }) ?? upcoming.first else { return nil }
        let diff = max(0, JulianDate.gregorianToJulian(next.date) - JulianDate.gregorianToJulian(todayMM.gregorian))
        return (next, diff)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    headerBar
                    celestialHeroCard
                    dualCountdownRow
                    upcomingSection
                    almanacGridSection
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
            }
            .background(ThemeTokens.canvas)
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var headerBar: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 2) {
                Text(Self.gregorianHeaderFormatter.string(from: Date()))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(ThemeTokens.textSecondary)
                Text(L10n.today(settings.language))
                    .font(MyCalTypography.displayHero(myanmar: settings.language == .myanmar))
                    .foregroundStyle(ThemeTokens.textPrimary)
            }
            Spacer()
            Button {
                settings.language = settings.language == .myanmar ? .english : .myanmar
            } label: {
                Text(settings.language == .myanmar ? "မြန်မာ · EN" : "EN · မြန်မာ")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(ThemeTokens.textPrimary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(ThemeTokens.surface, in: Capsule())
                    .overlay(Capsule().stroke(ThemeTokens.border, lineWidth: 1))
            }
            .buttonStyle(.plain)
        }
    }

    private var celestialHeroCard: some View {
        let yearKindText = todayMM.isBigWatat
            ? (settings.language == .myanmar ? "ဝါကြီးထပ်နှစ်" : "Big Watat")
            : (todayMM.isWatatYear
                ? (settings.language == .myanmar ? "ဝါငယ်ထပ်နှစ်" : "Small Watat")
                : (settings.language == .myanmar ? "သာမန်နှစ်" : "Common Year"))

        return VStack(spacing: 10) {
            MoonPhaseView(phase: todayMM.moonPhase, size: 58)
                .padding(.bottom, 2)

            Text(L10n.fullMyanmarDateString(todayMM, language: settings.language, numerals: myanmarNumerals))
                .font(.custom("Noto Sans Myanmar", size: 21).weight(.bold))
                .foregroundStyle(ThemeTokens.textPrimary)
                .multilineTextAlignment(.center)
                .myanmarSafe(lineSpacing: 4)

            Text(L10n.yearEraLine(todayMM, language: settings.language, numerals: myanmarNumerals))
                .font(MyCalTypography.body(myanmar: settings.language == .myanmar))
                .foregroundStyle(ThemeTokens.textSecondary)
                .myanmarSafe(lineSpacing: 2)

            HStack(spacing: 8) {
                Text(L10n.text(almanac.dayQuality, language: settings.language))
                    .font(MyCalTypography.microBadge)
                    .foregroundStyle(almanac.isPyathada ? ThemeTokens.vermilion : ThemeTokens.gold)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 5)
                    .background(almanac.isPyathada ? ThemeTokens.vermilionSoft : ThemeTokens.goldSoft, in: Capsule())

                Text(yearKindText)
                    .font(MyCalTypography.microBadge)
                    .foregroundStyle(ThemeTokens.textPrimary)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 5)
                    .background(ThemeTokens.surfaceSubtle, in: Capsule())
            }
            .padding(.top, 2)
        }
        .padding(.vertical, 24)
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity)
        .background(ThemeTokens.surface, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(ThemeTokens.gold.opacity(0.22), lineWidth: 1)
        )
    }

    private var dualCountdownRow: some View {
        let thingyanDaysStr = L10n.formatNumber(countdown.daysRemaining, numerals: myanmarNumerals)
        let akyaStr = "\(countdown.akya.month)/\(countdown.akya.day)"

        return HStack(spacing: 10) {
            if let sab = nextSabbathInfo {
                let sabDays = L10n.formatNumber(sab.daysRemaining, numerals: myanmarNumerals)
                Button {
                    onSelectDate?(sab.item.date.toDate())
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(settings.language == .myanmar ? "လာမည့် ဥပုသ်" : "NEXT SABBATH")
                            .font(.system(size: 10.5, weight: .bold))
                            .foregroundStyle(ThemeTokens.gold)
                        Text(sab.daysRemaining == 0 ? L10n.today(settings.language) : (settings.language == .myanmar ? "\(sabDays) ရက်" : "\(sabDays) days"))
                            .font(.system(size: 24, weight: .bold).monospacedDigit())
                            .foregroundStyle(ThemeTokens.textPrimary)
                        Text("\(sab.item.date.month)/\(sab.item.date.day) · \(L10n.text(sab.item.title, language: settings.language))")
                            .font(.custom("Noto Sans Myanmar", size: 11).weight(.medium))
                            .foregroundStyle(ThemeTokens.textSecondary)
                            .lineLimit(1)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(ThemeTokens.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(ThemeTokens.border, lineWidth: 1))
                }
                .buttonStyle(.plain)
            }

            Button {
                onSelectDate?(countdown.akya.toDate())
            } label: {
                VStack(alignment: .leading, spacing: 4) {
                    Text(settings.language == .myanmar ? "သင်္ကြန် \(L10n.formatNumber(countdown.targetYear, numerals: myanmarNumerals))" : "THINGYAN \(countdown.targetYear)")
                        .font(.system(size: 10.5, weight: .bold))
                        .foregroundStyle(ThemeTokens.vermilion)
                    Text(settings.language == .myanmar ? "\(thingyanDaysStr) ရက်" : "\(thingyanDaysStr)d")
                        .font(.system(size: 24, weight: .bold).monospacedDigit())
                        .foregroundStyle(ThemeTokens.vermilion)
                    Text(settings.language == .myanmar ? "အကျနေ့ · \(akyaStr)" : "Akya · \(akyaStr)")
                        .font(.custom("Noto Sans Myanmar", size: 11).weight(.medium))
                        .foregroundStyle(ThemeTokens.textSecondary)
                        .lineLimit(1)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(ThemeTokens.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(ThemeTokens.vermilion.opacity(0.2), lineWidth: 1))
            }
            .buttonStyle(.plain)
        }
    }

    private var upcomingSection: some View {
        let upcoming = Almanac.upcomingSabbathAndHolidays(from: todayMM.gregorian, limit: 3)
        return VStack(alignment: .leading, spacing: 8) {
            Text(L10n.upcomingSabbath(settings.language))
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(ThemeTokens.textSecondary)
                .textCase(.uppercase)
                .padding(.leading, 4)

            VStack(spacing: 0) {
                ForEach(Array(upcoming.enumerated()), id: \.element.id) { idx, item in
                    Button {
                        onSelectDate?(item.date.toDate())
                    } label: {
                        HStack(spacing: 12) {
                            Circle()
                                .fill(item.kind == .holiday ? ThemeTokens.vermilion : (item.kind == .sabbathEve ? ThemeTokens.sabbathEve : ThemeTokens.gold))
                                .frame(width: 9, height: 9)
                            Text(L10n.text(item.title, language: settings.language))
                                .font(.custom("Noto Sans Myanmar", size: 13.5).weight(.semibold))
                                .foregroundStyle(ThemeTokens.textPrimary)
                                .myanmarSafe(lineSpacing: 2)
                            Spacer()
                            Text("\(item.date.month)/\(item.date.day)")
                                .font(.system(size: 12, weight: .bold).monospacedDigit())
                                .foregroundStyle(item.kind == .holiday ? ThemeTokens.vermilion : ThemeTokens.textSecondary)
                                .padding(.horizontal, 9)
                                .padding(.vertical, 4)
                                .background(item.kind == .holiday ? ThemeTokens.vermilionSoft : ThemeTokens.surfaceSubtle, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                        }
                        .padding(.vertical, 12)
                        .padding(.horizontal, 14)
                    }
                    .buttonStyle(.plain)

                    if idx < upcoming.count - 1 {
                        Divider().overlay(ThemeTokens.border).padding(.leading, 35)
                    }
                }
            }
            .background(ThemeTokens.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(ThemeTokens.border, lineWidth: 1))
        }
    }

    private var almanacGridSection: some View {
        let cols = [GridItem(.flexible(), spacing: 9), GridItem(.flexible(), spacing: 9)]
        return VStack(alignment: .leading, spacing: 8) {
            Text(L10n.almanacAndBaydin(settings.language))
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(ThemeTokens.textSecondary)
                .textCase(.uppercase)
                .padding(.leading, 4)

            LazyVGrid(columns: cols, spacing: 9) {
                statTile(
                    label: settings.language == .myanmar ? "ရက်ကောင်း" : "Day Quality",
                    value: L10n.text(almanac.dayQuality, language: settings.language),
                    accent: almanac.isYatyaza ? ThemeTokens.gold : (almanac.isPyathada ? ThemeTokens.vermilion : ThemeTokens.textPrimary)
                )
                statTile(
                    label: settings.language == .myanmar ? "မဟာဘုတ်" : "Mahabote",
                    value: L10n.text(baydin.maharbote, language: settings.language),
                    accent: ThemeTokens.indigo
                )
                statTile(
                    label: settings.language == .myanmar ? "နဂါးလှည့်" : "Nagahle",
                    value: L10n.text(almanac.nagahle, language: settings.language),
                    accent: ThemeTokens.textPrimary
                )
                statTile(
                    label: settings.language == .myanmar ? "နေ့နံ" : "Weekday Animal",
                    value: L10n.text(baydin.myanmarAnimal, language: settings.language),
                    accent: ThemeTokens.textPrimary
                )
            }
        }
    }

    private func statTile(label: String, value: String, accent: Color) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label)
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(ThemeTokens.textSecondary)
                .textCase(.uppercase)
            Text(value)
                .font(.custom("Noto Sans Myanmar", size: 13.5).weight(.bold))
                .foregroundStyle(accent)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .myanmarSafe(lineSpacing: 1)
        }
        .padding(13)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ThemeTokens.surface, in: RoundedRectangle(cornerRadius: 15, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(ThemeTokens.border, lineWidth: 1))
    }
}
