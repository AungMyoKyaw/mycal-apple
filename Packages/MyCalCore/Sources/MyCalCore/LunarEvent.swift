import Foundation

public struct LunarEvent: Identifiable, Codable, Sendable, Equatable, Hashable {
    public var id: UUID
    public var title: String
    public var notes: String
    public var myanmarMonth: MyanmarMonthKind
    public var moonPhase: MoonPhase
    public var fortnightDay: Int
    public var isAnnualLunar: Bool
    public var reminderEnabled: Bool

    public init(
        id: UUID = UUID(),
        title: String,
        notes: String = "",
        myanmarMonth: MyanmarMonthKind,
        moonPhase: MoonPhase,
        fortnightDay: Int = 1,
        isAnnualLunar: Bool = true,
        reminderEnabled: Bool = true
    ) {
        self.id = id
        self.title = title
        self.notes = notes
        self.myanmarMonth = myanmarMonth
        self.moonPhase = moonPhase
        self.fortnightDay = Self.normalizedFortnightDay(fortnightDay, phase: moonPhase)
        self.isAnnualLunar = isAnnualLunar
        self.reminderEnabled = reminderEnabled
    }

    public static func normalizedFortnightDay(_ day: Int, phase: MoonPhase) -> Int {
        switch phase {
        case .full: return 15
        case .new: return 15
        case .waxing: return min(max(day, 1), 14)
        case .waning: return min(max(day, 1), 14)
        }
    }

    public func matches(_ mm: MyanmarDate) -> Bool {
        let monthMatches: Bool
        if mm.month == myanmarMonth {
            monthMatches = true
        } else if myanmarMonth == .waso && mm.month == .secondWaso {
            monthMatches = true
        } else {
            monthMatches = false
        }
        guard monthMatches, mm.moonPhase == moonPhase else { return false }

        switch moonPhase {
        case .full, .new:
            return true
        case .waxing, .waning:
            return mm.fortnightDay == fortnightDay
        }
    }

    /// Resolves all Gregorian dates in `year` where this lunar event occurs.
    public func occurrences(inGregorianYear year: Int) -> [GregorianDate] {
        let startJDN = JulianDate.gregorianToJulian(year: year, month: 1, day: 1)
        let endJDN = JulianDate.gregorianToJulian(year: year, month: 12, day: 31)
        var results: [GregorianDate] = []
        for jdn in startJDN...endJDN {
            let mm = CalendarEngine.myanmarDate(fromJDN: jdn)
            if matches(mm) {
                results.append(mm.gregorian)
            }
        }
        return results
    }
}
