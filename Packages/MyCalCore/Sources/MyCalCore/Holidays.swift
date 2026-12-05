import Foundation

public enum Holidays {
    /// Returns all Myanmar public holidays matching a given Gregorian date.
    public static func holidays(for gregorian: GregorianDate) -> [MyanmarHoliday] {
        let mm = CalendarEngine.myanmarDate(from: gregorian)
        return holidays(for: mm)
    }

    public static func holidays(for mm: MyanmarDate) -> [MyanmarHoliday] {
        var result: [MyanmarHoliday] = []
        let g = mm.gregorian

        // Fixed Gregorian holidays (every year)
        switch (g.month, g.day) {
        case (1, 1):
            result.append(MyanmarHoliday(
                date: g,
                title: LocalizedText(en: "New Year's Day", my: "နှစ်သစ်ကူးနေ့"),
                isThingyan: false
            ))
        case (1, 4):
            result.append(MyanmarHoliday(
                date: g,
                title: LocalizedText(en: "Independence Day", my: "လွတ်လပ်ရေးနေ့"),
                isThingyan: false
            ))
        case (2, 12):
            result.append(MyanmarHoliday(
                date: g,
                title: LocalizedText(en: "Union Day", my: "ပြည်ထောင်စုနေ့"),
                isThingyan: false
            ))
        case (2, 13):
            result.append(MyanmarHoliday(
                date: g,
                title: LocalizedText(en: "Union Day Holiday", my: "ပြည်ထောင်စုနေ့ ရုံးပိတ်ရက်"),
                isThingyan: false
            ))
        case (3, 2):
            result.append(MyanmarHoliday(
                date: g,
                title: LocalizedText(en: "Peasants' Day", my: "တောင်သူလယ်သမားနေ့"),
                isThingyan: false
            ))
        case (3, 27):
            result.append(MyanmarHoliday(
                date: g,
                title: LocalizedText(en: "Armed Forces Day", my: "တပ်မတော်နေ့"),
                isThingyan: false
            ))
        case (5, 1):
            result.append(MyanmarHoliday(
                date: g,
                title: LocalizedText(en: "Labour Day", my: "အလုပ်သမားနေ့"),
                isThingyan: false
            ))
        case (7, 19):
            result.append(MyanmarHoliday(
                date: g,
                title: LocalizedText(en: "Martyrs' Day", my: "အာဇာနည်နေ့"),
                isThingyan: false
            ))
        case (12, 25):
            result.append(MyanmarHoliday(
                date: g,
                title: LocalizedText(en: "Christmas Day", my: "ခရစ္စမတ်နေ့"),
                isThingyan: false
            ))
        default:
            break
        }

        // Thingyan & Myanmar New Year always fall in April; skip expensive calculation on other months.
        if g.month == 4 {
            for yr in [mm.year, mm.year + 1] {
                let th = ThingyanCalculator.thingyan(for: yr)
                if g == th.akyo {
                    result.append(MyanmarHoliday(
                        date: g,
                        title: LocalizedText(en: "Thingyan Akyo", my: "သင်္ကြန်အကြိုနေ့"),
                        isThingyan: true
                    ))
                } else if g == th.akya {
                    result.append(MyanmarHoliday(
                        date: g,
                        title: LocalizedText(en: "Thingyan Akya", my: "သင်္ကြန်အကျနေ့"),
                        isThingyan: true
                    ))
                } else if th.akyat.contains(g) {
                    result.append(MyanmarHoliday(
                        date: g,
                        title: LocalizedText(en: "Thingyan Akyat", my: "သင်္ကြန်အကြတ်နေ့"),
                        isThingyan: true
                    ))
                } else if g == th.atat {
                    result.append(MyanmarHoliday(
                        date: g,
                        title: LocalizedText(en: "Thingyan Atat", my: "သင်္ကြန်အတက်နေ့"),
                        isThingyan: true
                    ))
                } else if g == th.newYearDay {
                    result.append(MyanmarHoliday(
                        date: g,
                        title: LocalizedText(en: "Myanmar New Year", my: "မြန်မာနှစ်ဆန်းတစ်ရက်နေ့"),
                        isThingyan: true
                    ))
                }
            }
        }

        // Lunar holidays
        if mm.moonPhase == .full {
            switch mm.month {
            case .kason:
                result.append(MyanmarHoliday(
                    date: g,
                    title: LocalizedText(en: "Full Moon of Kason", my: "ကဆုန်လပြည့်နေ့"),
                    isThingyan: false
                ))
            case .waso, .secondWaso:
                result.append(MyanmarHoliday(
                    date: g,
                    title: LocalizedText(en: "Full Moon of Waso", my: "ဝါဆိုလပြည့်နေ့"),
                    isThingyan: false
                ))
            case .thadingyut:
                result.append(MyanmarHoliday(
                    date: g,
                    title: LocalizedText(en: "Full Moon of Thadingyut", my: "သီတင်းကျွတ်လပြည့်"),
                    isThingyan: false
                ))
            case .tazaungmon:
                result.append(MyanmarHoliday(
                    date: g,
                    title: LocalizedText(en: "Tazaungdaing", my: "တန်ဆောင်တိုင်"),
                    isThingyan: false
                ))
            case .tabaung:
                result.append(MyanmarHoliday(
                    date: g,
                    title: LocalizedText(en: "Full Moon of Tabaung", my: "တပေါင်းလပြည့်နေ့"),
                    isThingyan: false
                ))
            default:
                break
            }
        }

        if mm.month == .pyatho && mm.moonPhase == .waxing && mm.fortnightDay == 1 {
            result.append(MyanmarHoliday(
                date: g,
                title: LocalizedText(en: "Kayin New Year", my: "ကရင်နှစ်သစ်ကူးနေ့"),
                isThingyan: false
            ))
        }

        if mm.month == .thadingyut && mm.moonPhase == .waxing && mm.fortnightDay == 14 {
            result.append(MyanmarHoliday(
                date: g,
                title: LocalizedText(en: "Thadingyut Eve", my: "သီတင်းကျွတ်အကြိုနေ့"),
                isThingyan: false
            ))
        }

        if mm.month == .thadingyut && mm.moonPhase == .waning && mm.fortnightDay == 1 {
            result.append(MyanmarHoliday(
                date: g,
                title: LocalizedText(en: "Thadingyut Holiday", my: "သီတင်းကျွတ်ရုံးပိတ်ရက်"),
                isThingyan: false
            ))
        }

        if mm.month == .tazaungmon && mm.moonPhase == .waxing && mm.fortnightDay == 14 {
            result.append(MyanmarHoliday(
                date: g,
                title: LocalizedText(en: "Tazaungdaing Eve", my: "တန်ဆောင်တိုင်အကြိုနေ့"),
                isThingyan: false
            ))
        }

        if mm.month == .tazaungmon && mm.moonPhase == .waning && mm.fortnightDay == 10 {
            result.append(MyanmarHoliday(
                date: g,
                title: LocalizedText(en: "National Day", my: "အမျိုးသားနေ့"),
                isThingyan: false
            ))
        }

        // Chinese New Year & Eve (calculated every year via Chinese lunar calendar)
        if let chineseHoliday = chineseNewYearHoliday(for: g) {
            result.append(chineseHoliday)
        }

        // Announced year-specific public holidays (2026)
        if g.year == 2026 {
            switch (g.month, g.day) {
            case (1, 2):
                result.append(MyanmarHoliday(
                    date: g,
                    title: LocalizedText(en: "New Year's Holiday", my: "နှစ်သစ်ကူးရုံးပိတ်ရက်"),
                    isThingyan: false
                ))
            case (5, 28):
                result.append(MyanmarHoliday(
                    date: g,
                    title: LocalizedText(en: "Eid al-Adha", my: "အီးဒ်နေ့"),
                    isThingyan: false
                ))
            default:
                break
            }
        }

        return result
    }

    private static let chineseCalendar: Calendar = {
        var cal = Calendar(identifier: .chinese)
        cal.timeZone = TimeZone(identifier: "Asia/Yangon") ?? TimeZone(secondsFromGMT: 23400)!
        return cal
    }()

    private static let yangonGregorian: Calendar = {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Asia/Yangon") ?? TimeZone(secondsFromGMT: 23400)!
        return cal
    }()

    private static func chineseNewYearHoliday(for g: GregorianDate) -> MyanmarHoliday? {
        guard g.month == 1 || g.month == 2 else { return nil }
        guard let date = yangonGregorian.date(from: DateComponents(year: g.year, month: g.month, day: g.day, hour: 12)) else {
            return nil
        }
        let comps = chineseCalendar.dateComponents([.month, .day, .isLeapMonth], from: date)
        if comps.month == 1 && comps.day == 1 && !(comps.isLeapMonth ?? false) {
            return MyanmarHoliday(
                date: g,
                title: LocalizedText(en: "Chinese New Year", my: "တရုတ်နှစ်သစ်ကူးနေ့"),
                isThingyan: false
            )
        }
        if let tomorrow = yangonGregorian.date(byAdding: .day, value: 1, to: date) {
            let nextComps = chineseCalendar.dateComponents([.month, .day, .isLeapMonth], from: tomorrow)
            if nextComps.month == 1 && nextComps.day == 1 && !(nextComps.isLeapMonth ?? false) {
                return MyanmarHoliday(
                    date: g,
                    title: LocalizedText(en: "Chinese New Year Eve", my: "တရုတ်နှစ်သစ်ကူးအကြိုနေ့"),
                    isThingyan: false
                )
            }
        }
        return nil
    }
}
