import Foundation

public struct GregorianDate: Sendable, Equatable, Hashable {
    public let year: Int
    public let month: Int
    public let day: Int

    public init(year: Int, month: Int, day: Int) {
        self.year = year
        self.month = month
        self.day = day
    }

    public init(date: Date, calendar: Calendar = .gregorianCivil) {
        let comps = calendar.dateComponents([.year, .month, .day], from: date)
        self.year = comps.year ?? 2000
        self.month = comps.month ?? 1
        self.day = comps.day ?? 1
    }

    public func toDate(calendar: Calendar = .gregorianCivil) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12)) ?? Date()
    }
}

public extension Calendar {
    static let gregorianCivil: Calendar = {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone.autoupdatingCurrent
        return cal
    }()
}

public enum JulianDate {
    /// Convert Gregorian date to integer Julian Day Number (Fliegel-Van Flandern).
    public static func gregorianToJulian(year: Int, month: Int, day: Int) -> Int {
        let a = (month - 14) / 12
        let term1 = (1461 * (year + 4800 + a)) / 4
        let term2 = (367 * (month - 2 - 12 * a)) / 12
        let term3 = (3 * ((year + 4900 + a) / 100)) / 4
        return term1 + term2 - term3 + day - 32075
    }

    public static func gregorianToJulian(_ date: GregorianDate) -> Int {
        gregorianToJulian(year: date.year, month: date.month, day: date.day)
    }

    /// Convert integer Julian Day Number to Gregorian date.
    public static func julianToGregorian(_ jd: Int) -> GregorianDate {
        let l = jd + 68569
        let n = floorDiv(4 * l, 146097)
        let l2 = l - floorDiv(146097 * n + 3, 4)
        let i = floorDiv(4000 * (l2 + 1), 1461001)
        let l3 = l2 - floorDiv(1461 * i, 4) + 31
        let j = floorDiv(80 * l3, 2447)
        let day = l3 - floorDiv(2447 * j, 80)
        let l4 = floorDiv(j, 11)
        let month = j + 2 - 12 * l4
        let year = 100 * (n - 49) + i + l4
        return GregorianDate(year: year, month: month, day: day)
    }

    private static let utcGregorian: Calendar = {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: 0)!
        return cal
    }()

    /// Convert fractional Julian Day Number to UTC Date preserving time.
    public static func julianToUTCDate(_ jd: Double) -> Date {
        let jdInt = Int(floor(jd))
        let jdFrac = jd - Double(jdInt)
        let g = julianToGregorian(jdInt)

        let totalSeconds = jdFrac * 86400.0
        let hours = Int(floor(totalSeconds / 3600.0))
        let minutes = Int(floor(totalSeconds.truncatingRemainder(dividingBy: 3600.0) / 60.0))
        let seconds = Int(floor(totalSeconds.truncatingRemainder(dividingBy: 60.0)))

        return utcGregorian.date(from: DateComponents(
            year: g.year,
            month: g.month,
            day: g.day,
            hour: hours,
            minute: minutes,
            second: seconds
        )) ?? Date()
    }

    /// Weekday index (0 = Sunday ... 6 = Saturday) from Julian Day Number.
    public static func weekdayIndex(fromJDN jd: Int) -> Int {
        // JDN 0 was Monday; (jd + 1) % 7 yields 0 = Sunday, 1 = Monday, ..., 6 = Saturday
        let r = (jd + 1) % 7
        return r < 0 ? r + 7 : r
    }

    /// Floor division matching JS Math.floor(a / b) for positive b.
    @inline(__always)
    static func floorDiv(_ a: Int, _ b: Int) -> Int {
        let q = a / b
        let r = a % b
        return (r != 0 && ((r < 0) != (b < 0))) ? q - 1 : q
    }
}
