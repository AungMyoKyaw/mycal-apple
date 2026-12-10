import SwiftUI
import MyCalCore

private enum ConversionDirection: String, CaseIterable {
    case gregorianToMyanmar
    case myanmarToGregorian
}

struct iOSConverterTabView: View {
    @Environment(AppSettings.self) private var settings

    let onOpenInCalendar: (Date) -> Void

    @State private var direction: ConversionDirection = .gregorianToMyanmar
    @State private var inputDate = Date()
    @State private var mmYear = 1388
    @State private var mmMonth: MyanmarMonthKind = .tazaungmon
    @State private var mmPhase: MoonPhase = .waxing
    @State private var mmDay = 1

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

    private var convertedG: GregorianDate {
        let effectiveDay = (mmPhase == .full || mmPhase == .new) ? 15 : mmDay
        return CalendarEngine.gregorianDate(
            myanmarYear: mmYear,
            month: mmMonth,
            moonPhase: mmPhase,
            fortnightDay: effectiveDay
        )
    }

    private var convertedGDate: Date {
        convertedG.toDate()
    }

    private var convertedMMFromReverse: MyanmarDate {
        CalendarEngine.myanmarDate(from: convertedG)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("", selection: $direction) {
                        Text(settings.language == .myanmar ? "အင်္ဂလိပ် → မြန်မာ" : "Gregorian → Myanmar")
                            .tag(ConversionDirection.gregorianToMyanmar)
                        Text(settings.language == .myanmar ? "မြန်မာ → အင်္ဂလိပ်" : "Myanmar → Gregorian")
                            .tag(ConversionDirection.myanmarToGregorian)
                    }
                    .pickerStyle(.segmented)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 4, trailing: 0))
                }

                if direction == .gregorianToMyanmar {
                    gregorianToMyanmarSections
                } else {
                    myanmarToGregorianSections
                }
            }
            .navigationTitle(L10n.converterTab(settings.language))
        }
    }

    @ViewBuilder
    private var gregorianToMyanmarSections: some View {
        let mm = convertedMM
        let almanac = Almanac.info(for: mm)
        let holidays = Holidays.holidays(for: mm)

        Section(settings.language == .myanmar ? "အင်္ဂလိပ်ရက်စွဲ" : "Gregorian Date") {
            CustomGregorianDatePicker(selection: $inputDate, language: settings.language)
                .padding(.vertical, 4)
        }

        Section(settings.language == .myanmar ? "မြန်မာရက်စွဲ" : "Myanmar Date") {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 12) {
                    MoonPhaseView(phase: mm.moonPhase, size: 28)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(L10n.fullMyanmarDateString(mm, language: settings.language, numerals: myanmarNumerals))
                            .font(MyCalTypography.cardHeading(myanmar: settings.language == .myanmar))
                            .foregroundStyle(.primary)
                            .myanmarSafe(lineSpacing: 3)
                        Text(L10n.yearEraLine(mm, language: settings.language, numerals: myanmarNumerals))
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
                                .frame(width: 3, height: 18)
                            Text(L10n.text(holiday.title, language: settings.language))
                                .font(MyCalTypography.body(myanmar: settings.language == .myanmar))
                                .foregroundStyle(ThemeTokens.vermilion)
                        }
                    }
                }
            }
            .padding(.vertical, 4)

            Button {
                onOpenInCalendar(inputDate)
            } label: {
                Label(
                    settings.language == .myanmar ? "ပြက္ခဒိန်တွင် ကြည့်ရန်" : "View in Calendar",
                    systemImage: "calendar"
                )
            }
        }

        let baydin = Baydin.profile(for: mm.gregorian)
        Section(settings.language == .myanmar ? "ဗေဒင်နှင့် ပြက္ခဒိန်" : "Baydin & Almanac Profile") {
            LabeledContent(settings.language == .myanmar ? "နေ့နံ" : "Myanmar Zodiac", value: L10n.text(baydin.myanmarAnimal, language: settings.language))
            LabeledContent(settings.language == .myanmar ? "မဟာဘုတ်" : "Mahabote", value: L10n.text(baydin.maharbote, language: settings.language))
            LabeledContent(settings.language == .myanmar ? "ရက်ကောင်း" : "Almanac Quality", value: L10n.text(almanac.dayQuality, language: settings.language))
            LabeledContent(settings.language == .myanmar ? "နဂါးလှည့်" : "Nagahle", value: L10n.text(almanac.nagahle, language: settings.language))
        }
    }

    @ViewBuilder
    private var myanmarToGregorianSections: some View {
        let mm = convertedMMFromReverse
        let holidays = Holidays.holidays(for: mm)

        Section(settings.language == .myanmar ? "မြန်မာရက်စွဲ" : "Myanmar Date") {
            Picker(settings.language == .myanmar ? "မြန်မာနှစ်" : "Year", selection: $mmYear) {
                ForEach(1200...1500, id: \.self) { yr in
                    Text(L10n.formatNumber(yr, numerals: myanmarNumerals)).tag(yr)
                }
            }

            Picker(settings.language == .myanmar ? "လ" : "Month", selection: $mmMonth) {
                ForEach(MyanmarMonthKind.allCases, id: \.self) { month in
                    Text(L10n.monthName(month, language: settings.language)).tag(month)
                }
            }

            Picker(settings.language == .myanmar ? "လဆန်း/လဆုတ်" : "Moon Phase", selection: $mmPhase) {
                ForEach(MoonPhase.allCases, id: \.self) { phase in
                    Text(L10n.moonPhase(phase, language: settings.language)).tag(phase)
                }
            }

            if mmPhase == .waxing || mmPhase == .waning {
                Stepper(value: $mmDay, in: 1...15) {
                    HStack {
                        Text(settings.language == .myanmar ? "ရက်" : "Day")
                        Spacer()
                        Text(L10n.formatNumber(mmDay, numerals: myanmarNumerals))
                            .foregroundStyle(.secondary)
                            .monospacedDigit()
                    }
                }
            }
        }

        Section(settings.language == .myanmar ? "အင်္ဂလိပ်ရက်စွဲ" : "Gregorian Date") {
            VStack(alignment: .leading, spacing: 6) {
                Text(Self.fullGregorianFormatter.string(from: convertedGDate))
                    .font(.headline)
                    .foregroundStyle(.primary)

                if !holidays.isEmpty {
                    ForEach(holidays) { holiday in
                        Text(L10n.text(holiday.title, language: settings.language))
                            .font(MyCalTypography.body(myanmar: settings.language == .myanmar))
                            .foregroundStyle(ThemeTokens.vermilion)
                    }
                }
            }
            .padding(.vertical, 4)

            Button {
                onOpenInCalendar(convertedGDate)
            } label: {
                Label(
                    settings.language == .myanmar ? "ပြက္ခဒိန်တွင် ကြည့်ရန်" : "View in Calendar",
                    systemImage: "calendar"
                )
            }
        }
    }
}
