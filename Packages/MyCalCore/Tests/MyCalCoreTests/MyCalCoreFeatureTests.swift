import XCTest
@testable import MyCalCore

final class MyCalCoreFeatureTests: XCTestCase {
    func testLunarEventMatchingAndOccurrences() {
        let event = LunarEvent(
            title: "Tazaungmon Full Moon Donation",
            myanmarMonth: .tazaungmon,
            moonPhase: .full,
            fortnightDay: 15
        )
        let occurrences = event.occurrences(inGregorianYear: 2026)
        XCTAssertEqual(occurrences.count, 1)
        let mm = CalendarEngine.myanmarDate(from: occurrences[0])
        XCTAssertEqual(mm.month, .tazaungmon)
        XCTAssertEqual(mm.moonPhase, .full)
        XCTAssertTrue(event.matches(mm))
    }

    func testCalendarSearchFindsHolidaysGregorianMyanmarAndLunarEvents() {
        let holidayResults = CalendarSearch.search(query: "Union Day", aroundYear: 2026)
        XCTAssertTrue(holidayResults.contains { $0.date == GregorianDate(year: 2026, month: 2, day: 12) })

        let myanmarHolidayResults = CalendarSearch.search(query: "သီတင်းကျွတ်", aroundYear: 2026)
        XCTAssertFalse(myanmarHolidayResults.isEmpty)

        let gregorianResults = CalendarSearch.search(query: "2026-04-17", aroundYear: 2026)
        XCTAssertTrue(gregorianResults.contains { $0.date == GregorianDate(year: 2026, month: 4, day: 17) })

        let personalEvent = LunarEvent(
            title: "Mom Birthday",
            myanmarMonth: .kason,
            moonPhase: .waxing,
            fortnightDay: 5
        )
        let personalResults = CalendarSearch.search(
            query: "Mom Birthday",
            aroundYear: 2026,
            lunarEvents: [personalEvent]
        )
        XCTAssertTrue(personalResults.contains { $0.category == .lunarEvent })
    }

    func testICSExporterProducesValidCalendar() {
        let personalEvent = LunarEvent(
            title: "Family Offering",
            myanmarMonth: .waso,
            moonPhase: .full
        )
        let options = ICSExportOptions(
            years: [2026],
            includeHolidays: true,
            includeFullNewMoon: true,
            includeSabbath: false,
            includeThingyan: true,
            lunarEvents: [personalEvent],
            useMyanmarText: false
        )
        let ics = ICSExporter.generate(options: options)
        XCTAssertTrue(ics.hasPrefix("BEGIN:VCALENDAR\r\n"))
        XCTAssertTrue(ics.contains("BEGIN:VEVENT\r\n"))
        XCTAssertTrue(ics.contains("SUMMARY:Union Day\r\n"))
        XCTAssertTrue(ics.contains("SUMMARY:Family Offering\r\n"))
        XCTAssertTrue(ics.hasSuffix("END:VCALENDAR\r\n"))
    }
}
