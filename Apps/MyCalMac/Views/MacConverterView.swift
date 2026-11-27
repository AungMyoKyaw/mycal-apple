import SwiftUI
import MyCalCore

struct MacConverterView: View {
    @Environment(AppSettings.self) private var settings
    @State private var inputDate = Date()
    @State private var reverseYear = 1388
    @State private var reverseMonth: MyanmarMonthKind = .tazaungmon
    @State private var reversePhase: MoonPhase = .waning
    @State private var reverseDay = 6

    private var convertedMM: MyanmarDate {
        CalendarEngine.myanmarDate(from: inputDate)
    }

    private var convertedGregorian: GregorianDate {
        CalendarEngine.gregorianDate(
            myanmarYear: reverseYear,
            month: reverseMonth,
            moonPhase: reversePhase,
            fortnightDay: reverseDay
        )
    }

    var body: some View {
        ScrollView {
            HStack(alignment: .top, spacing: 20) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Gregorian → Myanmar")
                        .font(MyCalTypography.cardHeading())
                    DatePicker("Gregorian Date", selection: $inputDate, displayedComponents: .date)
                        .datePickerStyle(.graphical)
                    VStack(alignment: .leading, spacing: 6) {
                        Text(L10n.fullMyanmarDateString(convertedMM, language: settings.language, numerals: settings.numerals))
                            .font(MyCalTypography.screenTitle(myanmar: true))
                            .foregroundStyle(ThemeTokens.gold)
                            .myanmarSafe()
                        Text(L10n.yearEraLine(convertedMM, language: settings.language, numerals: settings.numerals))
                            .font(MyCalTypography.body(myanmar: true))
                            .foregroundStyle(ThemeTokens.textSecondary)
                            .myanmarSafe()
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(ThemeTokens.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .padding(16)
                .background(ThemeTokens.surfaceElevated, in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                VStack(alignment: .leading, spacing: 12) {
                    Text("Myanmar → Gregorian")
                        .font(MyCalTypography.cardHeading())
                    Stepper("Myanmar Year: \(reverseYear)", value: $reverseYear, in: 1200...1500)
                    Picker("Month", selection: $reverseMonth) {
                        ForEach(MyanmarMonthKind.allCases, id: \.self) { m in
                            Text(L10n.monthName(m, language: settings.language)).tag(m)
                        }
                    }
                    Picker("Moon Phase", selection: $reversePhase) {
                        ForEach(MoonPhase.allCases, id: \.self) { p in
                            Text(L10n.moonPhase(p, language: settings.language)).tag(p)
                        }
                    }
                    Stepper("Day: \(reverseDay)", value: $reverseDay, in: 1...15)

                    Text("\(convertedGregorian.year)-\(String(format: "%02d", convertedGregorian.month))-\(String(format: "%02d", convertedGregorian.day))")
                        .font(MyCalTypography.screenTitle())
                        .foregroundStyle(ThemeTokens.indigo)
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(ThemeTokens.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .padding(16)
                .background(ThemeTokens.surfaceElevated, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .padding(24)
        }
    }
}
