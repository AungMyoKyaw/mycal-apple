import SwiftUI
import MyCalCore

struct iOSConverterTabView: View {
    @Environment(AppSettings.self) private var settings
    @State private var inputDate = Date()
    @State private var reverseMode = false
    @State private var mmYear = 1388
    @State private var mmMonth: MyanmarMonthKind = .tazaungmon
    @State private var mmPhase: MoonPhase = .waning
    @State private var mmDay = 6

    private var convertedMM: MyanmarDate { CalendarEngine.myanmarDate(from: inputDate) }
    private var convertedG: GregorianDate {
        CalendarEngine.gregorianDate(myanmarYear: mmYear, month: mmMonth, moonPhase: mmPhase, fortnightDay: mmDay)
    }
    private var baydin: BaydinProfile { Baydin.profile(for: GregorianDate(date: inputDate)) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text(L10n.converterTab(settings.language))
                        .font(MyCalTypography.displayHero(myanmar: settings.language == .myanmar))
                    Spacer()
                    Toggle("MM→EN", isOn: $reverseMode)
                        .labelsHidden()
                }

                if !reverseMode {
                    DatePicker("Gregorian Date", selection: $inputDate, displayedComponents: .date)
                        .padding(12)
                        .background(ThemeTokens.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    VStack(alignment: .leading, spacing: 4) {
                        Text(L10n.fullMyanmarDateString(convertedMM, language: settings.language, numerals: settings.numerals))
                            .font(MyCalTypography.cardHeading(myanmar: true))
                            .foregroundStyle(ThemeTokens.gold)
                            .myanmarSafe()
                        Text(L10n.yearEraLine(convertedMM, language: settings.language, numerals: settings.numerals))
                            .font(MyCalTypography.myanmar(size: 12, weight: .medium))
                            .foregroundStyle(ThemeTokens.textSecondary)
                            .myanmarSafe(lineSpacing: 2)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(ThemeTokens.surfaceElevated, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                } else {
                    VStack(alignment: .leading, spacing: 10) {
                        Stepper("Year: \(mmYear)", value: $mmYear, in: 1200...1500)
                        Picker("Month", selection: $mmMonth) {
                            ForEach(MyanmarMonthKind.allCases, id: \.self) { Text(L10n.monthName($0, language: settings.language)).tag($0) }
                        }
                        Picker("Phase", selection: $mmPhase) {
                            ForEach(MoonPhase.allCases, id: \.self) { Text(L10n.moonPhase($0, language: settings.language)).tag($0) }
                        }
                        Stepper("Day: \(mmDay)", value: $mmDay, in: 1...15)
                        Text("\(convertedG.year)-\(String(format: "%02d", convertedG.month))-\(String(format: "%02d", convertedG.day))")
                            .font(MyCalTypography.screenTitle())
                            .foregroundStyle(ThemeTokens.indigo)
                    }
                    .padding(14)
                    .background(ThemeTokens.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    card("Maharbote", L10n.text(baydin.maharbote, language: settings.language), ThemeTokens.gold)
                    card("Weekday", "\(L10n.text(baydin.myanmarWeekday, language: settings.language)) (\(L10n.text(baydin.myanmarAnimal, language: settings.language)))", ThemeTokens.vermilion)
                    card("Chinese", L10n.text(baydin.chineseZodiac, language: settings.language), ThemeTokens.indigo)
                    card("Western", L10n.text(baydin.westernZodiac, language: settings.language), ThemeTokens.sabbathEve)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Numerology · ဂဏန်းဗေဒင်")
                        .font(MyCalTypography.cardHeading(myanmar: true))
                    Text("Digital Root: \(L10n.formatNumber(baydin.numerologyRoot, numerals: settings.numerals)) · \(baydin.numerologyWords)")
                        .font(MyCalTypography.body(myanmar: true))
                        .foregroundStyle(ThemeTokens.textSecondary)
                        .myanmarSafe(lineSpacing: 2)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(ThemeTokens.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .padding(16)
        }
        .background(ThemeTokens.canvas)
    }

    private func card(_ title: String, _ value: String, _ accent: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.system(size: 11, weight: .semibold)).foregroundStyle(ThemeTokens.textSecondary)
            Text(value).font(MyCalTypography.cardHeading(myanmar: true)).foregroundStyle(accent).myanmarSafe(lineSpacing: 2)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ThemeTokens.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
