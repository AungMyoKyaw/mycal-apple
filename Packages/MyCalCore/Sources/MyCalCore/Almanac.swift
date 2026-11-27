import Foundation

public enum Almanac {
    /// Sabbath (`ဥပုသ်`) on 8th waxing, Full Moon (15th), 8th waning, and New Moon (monthLength).
    /// Sabbath Eve (`အဖိတ်`) on the day immediately preceding each Sabbath.
    public static func sabbathStatus(for mm: MyanmarDate) -> SabbathStatus {
        if mm.moonPhase == .full || mm.moonPhase == .new || mm.fortnightDay == 8 {
            return .sabbath
        }
        if mm.monthDay == 7 || mm.monthDay == 14 || mm.monthDay == 22 || mm.monthDay == mm.monthLength - 1 {
            return .sabbathEve
        }
        return .none
    }

    /// Standard Yan Naing Aye Myanmar calendar Yatyaza (`ရက်ရာဇာ`) formula.
    public static func isYatyaza(month: MyanmarMonthKind, weekdayIndex: Int) -> Bool {
        let m = normalizedMonthIndex(month)
        let pa = ((m % 4) * 2 + 1) % 7
        return weekdayIndex == pa || weekdayIndex == ((pa + 4) % 7)
    }

    /// Standard Yan Naing Aye Myanmar calendar Pyathada (`ပြဿဒါး`) formula.
    public static func isPyathada(month: MyanmarMonthKind, weekdayIndex: Int) -> Bool {
        let m = normalizedMonthIndex(month)
        let idx = m % 4
        let table = [1, 3, 5, 0] // Mon, Wed, Fri, Sun
        return weekdayIndex == table[idx]
    }

    /// Dragon head direction (`နဂါးလှည့်`) by Myanmar month.
    public static func nagahle(month: MyanmarMonthKind) -> LocalizedText {
        let m = normalizedMonthIndex(month)
        switch m {
        case 1, 2, 3:
            return LocalizedText(en: "West", my: "အနောက်")
        case 4, 5, 6:
            return LocalizedText(en: "North", my: "မြောက်")
        case 7, 8, 9:
            return LocalizedText(en: "East", my: "အရှေ့")
        default:
            return LocalizedText(en: "South", my: "တောင်")
        }
    }

    public static func info(for mm: MyanmarDate) -> AlmanacInfo {
        let sabbath = sabbathStatus(for: mm)
        let yatyaza = isYatyaza(month: mm.month, weekdayIndex: mm.weekdayIndex)
        let pyathada = isPyathada(month: mm.month, weekdayIndex: mm.weekdayIndex)

        let quality: LocalizedText
        if yatyaza {
            quality = LocalizedText(en: "Yatyaza (Auspicious)", my: "ရက်ရာဇာ")
        } else if pyathada {
            quality = LocalizedText(en: "Pyathada (Inauspicious)", my: "ပြဿဒါး")
        } else {
            quality = LocalizedText(en: "Neutral", my: "သာမန်")
        }

        return AlmanacInfo(
            sabbath: sabbath,
            isYatyaza: yatyaza,
            isPyathada: pyathada,
            dayQuality: quality,
            nagahle: nagahle(month: mm.month)
        )
    }

    private static func normalizedMonthIndex(_ month: MyanmarMonthKind) -> Int {
        switch month {
        case .firstWaso, .secondWaso: return 4
        default: return month.rawValue
        }
    }

    public struct UpcomingEvent: Sendable, Equatable, Hashable, Identifiable {
        public enum Kind: Sendable, Equatable, Hashable {
            case sabbathEve
            case sabbath
            case newMoon
            case holiday
        }

        public var id: String { "\(date.year)-\(date.month)-\(date.day)-\(title.en)" }
        public let date: GregorianDate
        public let title: LocalizedText
        public let kind: Kind
        public let daysFromStart: Int
    }

    public static func upcomingSabbathAndHolidays(from start: GregorianDate, limit: Int = 4) -> [UpcomingEvent] {
        let startJDN = JulianDate.gregorianToJulian(start)
        var results: [UpcomingEvent] = []

        for offset in 0..<90 {
            if results.count >= limit { break }
            let mm = CalendarEngine.myanmarDate(fromJDN: startJDN + offset)
            let g = mm.gregorian

            if let holiday = Holidays.holidays(for: mm).first {
                results.append(UpcomingEvent(date: g, title: holiday.title, kind: .holiday, daysFromStart: offset))
                continue
            }

            let sabbath = sabbathStatus(for: mm)
            if sabbath == .sabbathEve {
                results.append(UpcomingEvent(
                    date: g,
                    title: LocalizedText(en: "Sabbath Eve", my: "အဖိတ်နေ့"),
                    kind: .sabbathEve,
                    daysFromStart: offset
                ))
            } else if sabbath == .sabbath {
                if mm.moonPhase == .new {
                    results.append(UpcomingEvent(
                        date: g,
                        title: LocalizedText(en: "New Moon", my: "လကွယ်နေ့"),
                        kind: .newMoon,
                        daysFromStart: offset
                    ))
                } else {
                    results.append(UpcomingEvent(
                        date: g,
                        title: LocalizedText(en: "Sabbath", my: "ဥပုသ်နေ့"),
                        kind: .sabbath,
                        daysFromStart: offset
                    ))
                }
            }
        }
        return results
    }
}
