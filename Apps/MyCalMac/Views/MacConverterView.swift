import SwiftUI
import MyCalCore

struct MacConverterView: View {
    @Environment(AppSettings.self) private var settings

    let onOpenInCalendar: (Date) -> Void

    @State private var inputDate = Date()
    @State private var reverseYear = CalendarEngine.myanmarDate(from: Date()).year
    @State private var reverseMonth: MyanmarMonthKind = .tazaungmon
    @State private var reversePhase: MoonPhase = .waning
    @State private var reverseDay = 6
    @State private var copiedLeft = false
    @State private var copiedRight = false

    private static let fullGregorianFormatter: DateFormatter = {
        let fmt = DateFormatter()
        fmt.dateFormat = "EEEE, MMMM d, yyyy"
        return fmt
    }()

    private var myanmarNumerals: NumeralStyle {
        settings.language == .myanmar ? .myanmar : .western
    }

    private var convertedMM: MyanmarDate {
        CalendarEngine.myanmarDate(from: inputDate)
    }

    private var convertedGregorian: GregorianDate {
        let effectiveDay = (reversePhase == .full || reversePhase == .new) ? 15 : reverseDay
        return CalendarEngine.gregorianDate(
            myanmarYear: reverseYear,
            month: reverseMonth,
            moonPhase: reversePhase,
            fortnightDay: effectiveDay
        )
    }

    private var convertedGregorianDate: Date {
        convertedGregorian.toDate()
    }

    private var reverseMM: MyanmarDate {
        CalendarEngine.myanmarDate(from: convertedGregorian)
    }

    var body: some View {
        ScrollView {
            HStack(alignment: .top, spacing: 20) {
                gregorianToMyanmarCard
                myanmarToGregorianCard
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: 920)
            .frame(maxWidth: .infinity)
            .padding(24)
        }
        .background(Color(nsColor: .windowBackgroundColor))
    }

    private var gregorianToMyanmarCard: some View {
        let mm = convertedMM
        let almanac = Almanac.info(for: mm)
        let holidays = Holidays.holidays(for: mm)

        return VStack(alignment: .leading, spacing: 14) {
            Text(settings.language == .myanmar ? "အင်္ဂလိပ် → မြန်မာ" : "Gregorian → Myanmar")
                .font(.headline)

            CustomGregorianDatePicker(selection: $inputDate, language: settings.language)
                .padding(12)
                .background(Color(nsColor: .windowBackgroundColor), in: RoundedRectangle(cornerRadius: 10, style: .continuous))

            resultBox(
                mm: mm,
                primaryText: L10n.fullMyanmarDateString(mm, language: settings.language, numerals: myanmarNumerals),
                secondaryText: L10n.yearEraLine(mm, language: settings.language, numerals: myanmarNumerals),
                isMyanmarPrimary: true,
                almanac: almanac,
                holidays: holidays
            )

            Spacer(minLength: 0)

            cardFooter(
                date: inputDate,
                copied: $copiedLeft
            )
        }
        .padding(18)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color(nsColor: .separatorColor).opacity(0.45), lineWidth: 1)
        )
    }

    private var myanmarToGregorianCard: some View {
        let mm = reverseMM
        let almanac = Almanac.info(for: mm)
        let holidays = Holidays.holidays(for: mm)

        return VStack(alignment: .leading, spacing: 14) {
            Text(settings.language == .myanmar ? "မြန်မာ → အင်္ဂလိပ်" : "Myanmar → Gregorian")
                .font(.headline)

            Form {
                Picker(settings.language == .myanmar ? "မြန်မာနှစ်" : "Myanmar Year", selection: $reverseYear) {
                    ForEach(1247...1500, id: \.self) { yr in
                        Text(L10n.formatNumber(yr, numerals: myanmarNumerals)).tag(yr)
                    }
                }

                Picker(settings.language == .myanmar ? "လ" : "Month", selection: $reverseMonth) {
                    ForEach(MyanmarMonthKind.allCases, id: \.self) { m in
                        Text(L10n.monthName(m, language: settings.language)).tag(m)
                    }
                }

                Picker(settings.language == .myanmar ? "လဆန်း/လဆုတ်" : "Moon Phase", selection: $reversePhase) {
                    ForEach(MoonPhase.allCases, id: \.self) { p in
                        Text(L10n.moonPhase(p, language: settings.language)).tag(p)
                    }
                }

                if reversePhase == .waxing || reversePhase == .waning {
                    Stepper(value: $reverseDay, in: 1...14) {
                        HStack {
                            Text(settings.language == .myanmar ? "ရက်" : "Day")
                            Spacer()
                            Text(L10n.formatNumber(reverseDay, numerals: myanmarNumerals))
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .formStyle(.grouped)
            .scrollContentBackground(.hidden)
            .frame(minHeight: 210)

            resultBox(
                mm: mm,
                primaryText: Self.fullGregorianFormatter.string(from: convertedGregorianDate),
                secondaryText: "\(L10n.fullMyanmarDateString(mm, language: settings.language, numerals: myanmarNumerals)) · \(L10n.formatNumber(mm.year, numerals: myanmarNumerals))",
                isMyanmarPrimary: false,
                almanac: almanac,
                holidays: holidays
            )

            Spacer(minLength: 0)

            cardFooter(
                date: convertedGregorianDate,
                copied: $copiedRight
            )
        }
        .padding(18)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color(nsColor: .separatorColor).opacity(0.45), lineWidth: 1)
        )
    }

    private func resultBox(
        mm: MyanmarDate,
        primaryText: String,
        secondaryText: String,
        isMyanmarPrimary: Bool,
        almanac: AlmanacInfo,
        holidays: [MyanmarHoliday]
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                MoonPhaseView(phase: mm.moonPhase, size: 26)
                VStack(alignment: .leading, spacing: 2) {
                    Text(primaryText)
                        .font(isMyanmarPrimary ? .custom("Noto Sans Myanmar", size: 16).weight(.semibold) : .title3.weight(.semibold))
                        .foregroundStyle(.primary)
                        .myanmarSafe(lineSpacing: 3)

                    Text(secondaryText)
                        .font(MyCalTypography.myanmar(size: 12, weight: .regular))
                        .foregroundStyle(.secondary)
                        .myanmarSafe(lineSpacing: 2)
                }
                Spacer()
                if let badge = almanac.sabbath.localized {
                    Text(L10n.text(badge, language: settings.language))
                        .font(MyCalTypography.microBadge)
                        .foregroundStyle(almanac.sabbath == .sabbath ? ThemeTokens.gold : ThemeTokens.sabbathEve)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            almanac.sabbath == .sabbath ? ThemeTokens.goldSoft : ThemeTokens.sabbathEveSoft,
                            in: Capsule()
                        )
                }
            }

            if !holidays.isEmpty {
                Divider()
                ForEach(holidays) { holiday in
                    HStack(spacing: 8) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(ThemeTokens.vermilion)
                            .frame(width: 3, height: 16)
                        Text(L10n.text(holiday.title, language: settings.language))
                            .font(MyCalTypography.body(myanmar: settings.language == .myanmar))
                            .foregroundStyle(ThemeTokens.vermilion)
                            .myanmarSafe(lineSpacing: 2)
                    }
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(nsColor: .windowBackgroundColor), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func cardFooter(date: Date, copied: Binding<Bool>) -> some View {
        HStack(spacing: 8) {
            Spacer()

            Button {
                let text = DateShareHelper.formattedSummary(
                    for: date,
                    language: settings.language,
                    numerals: myanmarNumerals
                )
                DateShareHelper.copyToPasteboard(text)
                copied.wrappedValue = true
                Task {
                    try? await Task.sleep(for: .seconds(1.5))
                    copied.wrappedValue = false
                }
            } label: {
                Label(
                    copied.wrappedValue ? (settings.language == .myanmar ? "ကူးပြီး" : "Copied") : (settings.language == .myanmar ? "ကူးယူ" : "Copy"),
                    systemImage: copied.wrappedValue ? "checkmark" : "doc.on.doc"
                )
                .font(.subheadline.weight(.medium))
                .padding(.vertical, 2)
            }
            .buttonStyle(.bordered)

            Button {
                onOpenInCalendar(date)
            } label: {
                Label(
                    settings.language == .myanmar ? "ပြက္ခဒိန်တွင် ကြည့်ရန်" : "View in Calendar",
                    systemImage: "calendar"
                )
                .font(.subheadline.weight(.medium))
                .padding(.vertical, 2)
            }
            .buttonStyle(.bordered)
        }
    }
}
