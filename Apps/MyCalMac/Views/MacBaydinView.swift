import SwiftUI
import MyCalCore

struct MacBaydinView: View {
    @Environment(AppSettings.self) private var settings
    @State private var birthDate = Date()

    private var profile: BaydinProfile {
        Baydin.profile(for: GregorianDate(date: birthDate))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                DatePicker("Birthdate", selection: $birthDate, displayedComponents: .date)
                    .frame(maxWidth: 320)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                    baydinCard("Maharbote", L10n.text(profile.maharbote, language: settings.language), ThemeTokens.gold)
                    baydinCard("Myanmar Weekday", "\(L10n.text(profile.myanmarWeekday, language: settings.language)) · \(L10n.text(profile.myanmarAnimal, language: settings.language))", ThemeTokens.vermilion)
                    baydinCard("Chinese Zodiac", L10n.text(profile.chineseZodiac, language: settings.language), ThemeTokens.indigo)
                    baydinCard("Western Zodiac", L10n.text(profile.westernZodiac, language: settings.language), ThemeTokens.sabbathEve)
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("Numerology · ဂဏန်းဗေဒင်")
                        .font(MyCalTypography.cardHeading(myanmar: true))
                    Text("Digital Root: \(L10n.formatNumber(profile.numerologyRoot, numerals: settings.numerals)) · \(profile.numerologyWords)")
                        .font(MyCalTypography.body(myanmar: true))
                        .foregroundStyle(ThemeTokens.textSecondary)
                        .myanmarSafe()
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(ThemeTokens.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .padding(24)
        }
    }

    private func baydinCard(_ title: String, _ value: String, _ accent: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(ThemeTokens.textSecondary)
            Text(value)
                .font(MyCalTypography.screenTitle(myanmar: true))
                .foregroundStyle(accent)
                .myanmarSafe()
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ThemeTokens.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
