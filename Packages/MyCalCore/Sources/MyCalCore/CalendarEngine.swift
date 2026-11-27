import Foundation

public enum CalendarEngine {
    public static let weekdayNames: [LocalizedText] = [
        LocalizedText(en: "Sunday", my: "တနင်္ဂနွေ"),
        LocalizedText(en: "Monday", my: "တနင်္လာ"),
        LocalizedText(en: "Tuesday", my: "အင်္ဂါ"),
        LocalizedText(en: "Wednesday", my: "ဗုဒ္ဓဟူး"),
        LocalizedText(en: "Thursday", my: "ကြာသပတေး"),
        LocalizedText(en: "Friday", my: "သောကြာ"),
        LocalizedText(en: "Saturday", my: "စနေ")
    ]

    @inline(__always)
    private static func positiveMod(_ n: Double, _ m: Double) -> Double {
        let r = n.truncatingRemainder(dividingBy: m)
        return r < 0 ? r + m : r
    }

    @inline(__always)
    private static func positiveMod(_ n: Int, _ m: Int) -> Int {
        let r = n % m
        return r < 0 ? r + m : r
    }

    public static func isWatatYear(_ myanmarYear: Int) -> (era: Int, ed: Double, isWatatYear: Bool) {
        var ed = positiveMod(
            CalendarConstants.solarYear * Double(myanmarYear + CalendarConstants.kaliYuga),
            CalendarConstants.lunarMonth
        )
        let era: Int
        var isWatat: Bool

        if myanmarYear >= 1312 {
            era = 3
            if ed < CalendarConstants.ThirdEra.ta {
                ed += CalendarConstants.lunarMonth
            }
            isWatat = ed >= CalendarConstants.ThirdEra.tw
        } else if myanmarYear >= 1217 {
            era = 2
            if ed < CalendarConstants.SecondEra.ta {
                ed += CalendarConstants.lunarMonth
            }
            isWatat = ed >= CalendarConstants.SecondEra.tw
        } else {
            era = 1
            if ed < CalendarConstants.FirstEra.ta {
                ed += CalendarConstants.lunarMonth
            }
            let metonic = positiveMod(myanmarYear * 7 + 2, 19)
            isWatat = [2, 5, 7, 10, 13, 15, 18].contains(metonic)
        }

        let exceptions = CalendarConstants.exceptions(for: myanmarYear)
        if let wte = exceptions.wte[myanmarYear] {
            isWatat = (wte == 1)
        }

        return (era, ed, isWatat)
    }

    public static func wasoFullMoonJDN(myanmarYear: Int, era: Int, ed: Double, isWatat: Bool) -> Int {
        guard isWatat else { return 0 }

        let wo: Double
        switch era {
        case 1:
            wo = myanmarYear < 1100 ? CalendarConstants.FirstEra.wo1 : CalendarConstants.FirstEra.wo2
        case 2:
            wo = CalendarConstants.SecondEra.wo
        default:
            wo = CalendarConstants.ThirdEra.wo
        }

        var w = Int((CalendarConstants.solarYear * Double(myanmarYear)
            + CalendarConstants.myanmarEpoch
            - ed
            + 4.5 * CalendarConstants.lunarMonth
            + wo).rounded())

        let exceptions = CalendarConstants.exceptions(for: myanmarYear)
        if let fme = exceptions.fme[myanmarYear] {
            w += fme
        }
        return w
    }

    public static func watatInfo(for myanmarYear: Int) -> WatatYearInfo {
        let current = isWatatYear(myanmarYear)

        var prevYear = myanmarYear - 1
        while prevYear > 0 {
            let prev = isWatatYear(prevYear)
            if prev.isWatatYear {
                let currentWaso = wasoFullMoonJDN(
                    myanmarYear: myanmarYear,
                    era: current.era,
                    ed: current.ed,
                    isWatat: current.isWatatYear
                )
                let nearestWaso = wasoFullMoonJDN(
                    myanmarYear: prevYear,
                    era: prev.era,
                    ed: prev.ed,
                    isWatat: true
                )
                let isBigWatat = current.isWatatYear && ((currentWaso - nearestWaso) % 354 != 30)
                return WatatYearInfo(
                    era: current.era,
                    excessDays: current.ed,
                    isWatatYear: current.isWatatYear,
                    isBigWatat: isBigWatat,
                    nearestWatatYear: prevYear,
                    nearestWasoJDN: nearestWaso
                )
            }
            prevYear -= 1
        }

        // Fallback for year <= 0
        let zero = isWatatYear(0)
        let zeroWaso = wasoFullMoonJDN(myanmarYear: 0, era: zero.era, ed: zero.ed, isWatat: true)
        return WatatYearInfo(
            era: current.era,
            excessDays: current.ed,
            isWatatYear: current.isWatatYear,
            isBigWatat: false,
            nearestWatatYear: 0,
            nearestWasoJDN: zeroWaso
        )
    }

    public static func firstDayOfTaguJDN(for myanmarYear: Int) -> Int {
        let info = watatInfo(for: myanmarYear)
        let yd = myanmarYear - info.nearestWatatYear
        return info.nearestWasoJDN + 354 * yd - 102
    }

    /// Convert GregorianDate to MyanmarDate.
    public static func myanmarDate(from gregorian: GregorianDate) -> MyanmarDate {
        let jdn = JulianDate.gregorianToJulian(gregorian)
        return myanmarDate(fromJDN: jdn, gregorian: gregorian)
    }

    public static func myanmarDate(from date: Date, calendar: Calendar = .gregorianCivil) -> MyanmarDate {
        myanmarDate(from: GregorianDate(date: date, calendar: calendar))
    }

    public static func myanmarDate(fromJDN jdn: Int, gregorian: GregorianDate? = nil) -> MyanmarDate {
        let g = gregorian ?? JulianDate.julianToGregorian(jdn)
        let mmYear = Int(floor((Double(jdn) - 0.5 - CalendarConstants.myanmarEpoch) / CalendarConstants.solarYear))
        let watat = watatInfo(for: mmYear)
        let c = watat.isWatatYear ? 0 : 1
        let b = watat.isBigWatat ? 1 : 0
        let tg1 = watat.nearestWasoJDN + 354 * (mmYear - watat.nearestWatatYear) - 102

        var dd = jdn - tg1 + 1
        let myl = 354 + 30 * (1 - c) + b
        let mmt = JulianDate.floorDiv(dd - 1, myl)
        if mmt != 0 {
            dd -= mmt * myl
        }

        let a = JulianDate.floorDiv(dd + 423, 512)
        let mm = Int(floor((Double(dd - a * b + 30 * a * c) + 29.26) / 29.544))
        let e = JulianDate.floorDiv(mm + 12, 16)
        let f = JulianDate.floorDiv(mm + 11, 16)
        let md = dd - Int(floor(29.544 * Double(mm) - 29.26)) - b * e + 30 * c * f
        let mmAdjusted = mm + 3 * f - 4 * e

        var mml = 30 - (mmAdjusted % 2)
        if mmAdjusted == 3 {
            mml += b
        }

        let monthKind: MyanmarMonthKind
        if c == 0 && mmAdjusted == 4 {
            monthKind = .secondWaso
        } else if c == 0 && mmAdjusted == 0 {
            monthKind = .firstWaso
        } else if c == 1 && mmAdjusted == 4 {
            monthKind = .waso
        } else {
            monthKind = MyanmarMonthKind(rawValue: mmAdjusted) ?? .tagu
        }

        let fd = md - 15 * JulianDate.floorDiv(md, 16)
        let mpRaw = JulianDate.floorDiv(md + 1, 16) + JulianDate.floorDiv(md, 16) + JulianDate.floorDiv(md, mml)
        let moonPhase = MoonPhase(rawValue: min(max(mpRaw, 0), 3)) ?? .waxing

        return MyanmarDate(
            year: mmYear,
            buddhistEraYear: mmYear + 1182,
            month: monthKind,
            monthLength: mml,
            monthDay: md,
            fortnightDay: fd,
            moonPhase: moonPhase,
            weekdayIndex: JulianDate.weekdayIndex(fromJDN: jdn),
            isWatatYear: watat.isWatatYear,
            isBigWatat: watat.isBigWatat,
            julianDay: jdn,
            gregorian: g
        )
    }

    public struct MonthGridDay: Sendable, Equatable, Hashable, Identifiable {
        public var id: String { "\(gregorian.year)-\(gregorian.month)-\(gregorian.day)" }
        public let date: Date
        public let gregorian: GregorianDate
        public let isCurrentMonth: Bool
    }

    public static func monthGrid(containing date: Date, calendar: Calendar = .gregorianCivil) -> [MonthGridDay] {
        guard let monthStart = calendar.dateInterval(of: .month, for: date)?.start,
              let range = calendar.range(of: .day, in: .month, for: monthStart) else {
            return []
        }
        let firstWeekday = calendar.component(.weekday, from: monthStart) - 1
        var items: [MonthGridDay] = []

        if firstWeekday > 0 {
            for offset in stride(from: -firstWeekday, to: 0, by: 1) {
                if let d = calendar.date(byAdding: .day, value: offset, to: monthStart) {
                    items.append(MonthGridDay(date: d, gregorian: GregorianDate(date: d, calendar: calendar), isCurrentMonth: false))
                }
            }
        }
        for dayOffset in 0..<range.count {
            if let d = calendar.date(byAdding: .day, value: dayOffset, to: monthStart) {
                items.append(MonthGridDay(date: d, gregorian: GregorianDate(date: d, calendar: calendar), isCurrentMonth: true))
            }
        }
        while items.count % 7 != 0 {
            if let last = items.last?.date, let d = calendar.date(byAdding: .day, value: 1, to: last) {
                items.append(MonthGridDay(date: d, gregorian: GregorianDate(date: d, calendar: calendar), isCurrentMonth: false))
            } else {
                break
            }
        }
        return items
    }

    /// Returns ordered Myanmar months and their lengths for a given Myanmar year.
    public static func monthsInYear(_ myanmarYear: Int) -> [(kind: MyanmarMonthKind, length: Int)] {
        let watat = watatInfo(for: myanmarYear)
        let b = watat.isBigWatat ? 1 : 0
        var months: [(kind: MyanmarMonthKind, length: Int)] = [
            (.tagu, 29),
            (.kason, 30),
            (.nayon, 29 + (watat.isWatatYear ? b : 0)),
            (.waso, 30),
            (.wagaung, 29),
            (.tawthalin, 30),
            (.thadingyut, 29),
            (.tazaungmon, 30),
            (.nadaw, 29),
            (.pyatho, 30),
            (.tabodwe, 29),
            (.tabaung, 30)
        ]
        if watat.isWatatYear {
            months[3] = (.firstWaso, 30)
            months.insert((.secondWaso, 30), at: 4)
        }
        return months
    }

    /// Reverse conversion: Myanmar (year, month, moonPhase, fortnightDay) -> GregorianDate.
    public static func gregorianDate(
        myanmarYear: Int,
        month: MyanmarMonthKind,
        moonPhase: MoonPhase,
        fortnightDay: Int
    ) -> GregorianDate {
        let tg1 = firstDayOfTaguJDN(for: myanmarYear)
        let months = monthsInYear(myanmarYear)

        var dayOffset = 0
        var targetLength = 30
        var found = false

        for item in months {
            if item.kind == month {
                targetLength = item.length
                found = true
                break
            }
            dayOffset += item.length
        }

        // If user asked for First/Second Waso in a common year, fall back to Waso
        if !found && (month == .firstWaso || month == .secondWaso) {
            dayOffset = 0
            for item in months {
                if item.kind == .waso {
                    targetLength = item.length
                    break
                }
                dayOffset += item.length
            }
        } else if !found && month == .waso {
            dayOffset = 0
            for item in months {
                if item.kind == .secondWaso {
                    targetLength = item.length
                    break
                }
                dayOffset += item.length
            }
        }

        let md: Int
        switch moonPhase {
        case .waxing:
            md = min(max(fortnightDay, 1), 14)
        case .full:
            md = 15
        case .waning:
            md = min(max(15 + fortnightDay, 16), targetLength - 1)
        case .new:
            md = targetLength
        }

        let jdn = tg1 + dayOffset + (md - 1)
        return JulianDate.julianToGregorian(jdn)
    }
}
