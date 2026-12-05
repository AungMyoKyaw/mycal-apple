import XCTest
@testable import MyCalCore

final class MyCalCoreTests: XCTestCase {
    func testHistoricalIndependenceDay() {
        let mm = CalendarEngine.myanmarDate(from: GregorianDate(year: 1948, month: 1, day: 4))
        XCTAssertEqual(mm.year, 1309)
        XCTAssertEqual(mm.buddhistEraYear, 2491)
        XCTAssertEqual(mm.month, .pyatho)
        XCTAssertEqual(mm.moonPhase, .waning)
        XCTAssertEqual(mm.fortnightDay, 9)
        XCTAssertEqual(mm.weekday.en, "Sunday")

        let holidays = Holidays.holidays(for: mm)
        XCTAssertTrue(holidays.contains { $0.title.en == "Independence Day" })
    }

    func testNov27_2026AndSabbath() {
        let nov27 = CalendarEngine.myanmarDate(from: GregorianDate(year: 2026, month: 11, day: 27))
        XCTAssertEqual(nov27.year, 1388)
        XCTAssertEqual(nov27.buddhistEraYear, 2570)
        XCTAssertEqual(nov27.month, .tazaungmon)
        XCTAssertEqual(nov27.weekday.en, "Friday")

        // Verify Sabbath & Sabbath Eve consistency
        let startJDN = JulianDate.gregorianToJulian(year: 2026, month: 11, day: 1)
        var foundSabbath = false
        var foundEve = false
        for jdn in startJDN..<(startJDN + 30) {
            let mm = CalendarEngine.myanmarDate(fromJDN: jdn)
            let status = Almanac.sabbathStatus(for: mm)
            if status == .sabbath {
                foundSabbath = true
                let prev = CalendarEngine.myanmarDate(fromJDN: jdn - 1)
                XCTAssertEqual(Almanac.sabbathStatus(for: prev), .sabbathEve)
            }
            if status == .sabbathEve {
                foundEve = true
            }
        }
        XCTAssertTrue(foundSabbath)
        XCTAssertTrue(foundEve)
    }

    func testThingyanCountdownFromNov27_2026() {
        let countdown = ThingyanCalculator.nextThingyanCountdown(
            from: GregorianDate(year: 2026, month: 11, day: 27)
        )
        XCTAssertEqual(countdown.targetYear, 1389)
        XCTAssertEqual(countdown.akya.year, 2027)
        XCTAssertEqual(countdown.akya.month, 4)
        XCTAssertTrue(countdown.daysRemaining >= 135 && countdown.daysRemaining <= 140)

        // Cool-Emerald worked example: 1375 ME Atat = 2013-04-16, New Year = 2013-04-17
        let th1375 = ThingyanCalculator.thingyan(for: 1375)
        XCTAssertEqual(th1375.atat, GregorianDate(year: 2013, month: 4, day: 16))
        XCTAssertEqual(th1375.newYearDay, GregorianDate(year: 2013, month: 4, day: 17))
    }

    func testBaydinCalculations() {
        let profile = Baydin.profile(for: GregorianDate(year: 1948, month: 1, day: 4))
        XCTAssertEqual(profile.westernZodiac.en, "Capricorn")
        XCTAssertEqual(profile.chineseZodiac.en, "Rat")
        XCTAssertEqual(profile.numerologyRoot, 4)
        XCTAssertEqual(Baydin.profile(for: GregorianDate(year: 2026, month: 12, day: 29)).numerologyRoot, 2)
        XCTAssertEqual(Numerals.toMyanmar(1388), "၁၃၈၈")
        XCTAssertEqual(Numerals.toWestern("၁၃၈၈"), "1388")
        XCTAssertEqual(Numerals.toBurmeseWords(4), "လေး")
    }

    func testJulianAndReverseConversionRoundTrip() {
        let startJDN = JulianDate.gregorianToJulian(year: 2020, month: 1, day: 1)
        let endJDN = JulianDate.gregorianToJulian(year: 2029, month: 12, day: 31)
        for jdn in stride(from: startJDN, through: endJDN, by: 7) {
            let g = JulianDate.julianToGregorian(jdn)
            XCTAssertEqual(JulianDate.gregorianToJulian(g), jdn)
            let mm = CalendarEngine.myanmarDate(from: g)
            // Skip Hnaung Tagu / Hnaung Kason (month 1/2 in Gregorian months 3/4)
            if (mm.month == .tagu || mm.month == .kason) && g.month <= 4 {
                continue
            }
            let roundTrip = CalendarEngine.gregorianDate(
                myanmarYear: mm.year,
                month: mm.month,
                moonPhase: mm.moonPhase,
                fortnightDay: mm.fortnightDay
            )
            XCTAssertEqual(roundTrip, g, "Failed round-trip for \(g) -> \(mm)")
        }
    }

    func testAlmanacUpcomingAndMonthGrid() {
        let start = GregorianDate(year: 2026, month: 11, day: 1)
        let upcoming = Almanac.upcomingSabbathAndHolidays(from: start, limit: 4)
        XCTAssertEqual(upcoming.count, 4)

        let info = Almanac.info(for: CalendarEngine.myanmarDate(from: start))
        XCTAssertFalse(info.nagahle.en.isEmpty)
        XCTAssertFalse(info.dayQuality.my.isEmpty)

        let grid = CalendarEngine.monthGrid(containing: start.toDate())
        XCTAssertEqual(grid.count % 7, 0)
        XCTAssertEqual(grid.filter(\.isCurrentMonth).count, 30)
    }

    func testLunarAndFixedHolidays() {
        // Union Day
        XCTAssertTrue(Holidays.holidays(for: GregorianDate(year: 2026, month: 2, day: 12)).contains { $0.title.en == "Union Day" })
        // Martyrs' Day
        XCTAssertTrue(Holidays.holidays(for: GregorianDate(year: 2026, month: 7, day: 19)).contains { $0.title.en == "Martyrs' Day" })
        // Scan 2026 for Full Moon of Kason & Thadingyut
        let startJDN = JulianDate.gregorianToJulian(year: 2026, month: 1, day: 1)
        var foundKason = false
        var foundThadingyut = false
        for jdn in startJDN..<(startJDN + 365) {
            let mm = CalendarEngine.myanmarDate(fromJDN: jdn)
            let titles = Holidays.holidays(for: mm).map(\.title.en)
            if titles.contains("Full Moon of Kason") { foundKason = true }
            if titles.contains("Full Moon of Thadingyut") { foundThadingyut = true }
        }
        XCTAssertTrue(foundKason)
        XCTAssertTrue(foundThadingyut)

        // New Year's Day (fixed every year)
        XCTAssertTrue(Holidays.holidays(for: GregorianDate(year: 2026, month: 1, day: 1)).contains { $0.title.en == "New Year's Day" })
        // 3-day Thadingyut (Oct 25, 26, 27 in 2026)
        XCTAssertTrue(Holidays.holidays(for: GregorianDate(year: 2026, month: 10, day: 25)).contains { $0.title.en == "Thadingyut Eve" })
        XCTAssertTrue(Holidays.holidays(for: GregorianDate(year: 2026, month: 10, day: 26)).contains { $0.title.en == "Full Moon of Thadingyut" })
        XCTAssertTrue(Holidays.holidays(for: GregorianDate(year: 2026, month: 10, day: 27)).contains { $0.title.en == "Thadingyut Holiday" })
        // 2-day Tazaungdaing (Nov 23, 24 in 2026)
        XCTAssertTrue(Holidays.holidays(for: GregorianDate(year: 2026, month: 11, day: 23)).contains { $0.title.en == "Tazaungdaing Eve" })
        XCTAssertTrue(Holidays.holidays(for: GregorianDate(year: 2026, month: 11, day: 24)).contains { $0.title.en == "Tazaungdaing" })
        // Kayin New Year (Pyatho Waxing 1)
        let kayinDate = CalendarEngine.gregorianDate(myanmarYear: 1388, month: .pyatho, moonPhase: .waxing, fortnightDay: 1)
        XCTAssertTrue(Holidays.holidays(for: kayinDate).contains { $0.title.en == "Kayin New Year" })
        // Union Day Holiday repeats every year (Feb 13)
        XCTAssertTrue(Holidays.holidays(for: GregorianDate(year: 2027, month: 2, day: 13)).contains { $0.title.en == "Union Day Holiday" })
        // Chinese New Year & Eve calculated every year (2026: Feb 16-17, 2027: Feb 5-6)
        XCTAssertTrue(Holidays.holidays(for: GregorianDate(year: 2026, month: 2, day: 16)).contains { $0.title.en == "Chinese New Year Eve" })
        XCTAssertTrue(Holidays.holidays(for: GregorianDate(year: 2026, month: 2, day: 17)).contains { $0.title.en == "Chinese New Year" })
        XCTAssertTrue(Holidays.holidays(for: GregorianDate(year: 2027, month: 2, day: 6)).contains { $0.title.en == "Chinese New Year" })
        // 2026 announced holidays
        XCTAssertTrue(Holidays.holidays(for: GregorianDate(year: 2026, month: 5, day: 28)).contains { $0.title.en == "Eid al-Adha" })
    }
}
