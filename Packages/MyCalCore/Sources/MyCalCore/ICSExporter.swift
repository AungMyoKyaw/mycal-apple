import Foundation

public struct ICSExportOptions: Sendable {
    public let years: [Int]
    public let includeHolidays: Bool
    public let includeFullNewMoon: Bool
    public let includeSabbath: Bool
    public let includeThingyan: Bool
    public let lunarEvents: [LunarEvent]
    public let useMyanmarText: Bool

    public init(
        years: [Int],
        includeHolidays: Bool = true,
        includeFullNewMoon: Bool = true,
        includeSabbath: Bool = false,
        includeThingyan: Bool = true,
        lunarEvents: [LunarEvent] = [],
        useMyanmarText: Bool = false
    ) {
        self.years = years
        self.includeHolidays = includeHolidays
        self.includeFullNewMoon = includeFullNewMoon
        self.includeSabbath = includeSabbath
        self.includeThingyan = includeThingyan
        self.lunarEvents = lunarEvents
        self.useMyanmarText = useMyanmarText
    }
}

public enum ICSExporter {
    public static func generate(options: ICSExportOptions) -> String {
        var lines: [String] = [
            "BEGIN:VCALENDAR",
            "VERSION:2.0",
            "PRODID:-//MyCal//Myanmar Calendar//EN",
            "CALSCALE:GREGORIAN",
            "METHOD:PUBLISH",
            "X-WR-CALNAME:\(options.useMyanmarText ? "မြန်မာပြက္ခဒိန် (MyCal)" : "Myanmar Calendar (MyCal)")"
        ]

        let dtStamp = formatUTCStamp(Date())
        let sortedYears = Array(Set(options.years)).sorted()
        var seenUIDs = Set<String>()

        func addEvent(uid: String, date: GregorianDate, summary: String, description: String) {
            guard seenUIDs.insert(uid).inserted else { return }
            let startStr = formatAllDayDate(date)
            let nextJDN = JulianDate.gregorianToJulian(date) + 1
            let endDate = JulianDate.julianToGregorian(nextJDN)
            let endStr = formatAllDayDate(endDate)

            lines.append("BEGIN:VEVENT")
            lines.append("UID:\(uid)")
            lines.append("DTSTAMP:\(dtStamp)")
            lines.append("DTSTART;VALUE=DATE:\(startStr)")
            lines.append("DTEND;VALUE=DATE:\(endStr)")
            lines.append("SUMMARY:\(escapeICS(summary))")
            if !description.isEmpty {
                lines.append("DESCRIPTION:\(escapeICS(description))")
            }
            lines.append("END:VEVENT")
        }

        for year in sortedYears {
            let startJDN = JulianDate.gregorianToJulian(year: year, month: 1, day: 1)
            let endJDN = JulianDate.gregorianToJulian(year: year, month: 12, day: 31)

            for jdn in startJDN...endJDN {
                let mm = CalendarEngine.myanmarDate(fromJDN: jdn)
                let g = mm.gregorian
                let desc = myanmarDescription(mm, useMyanmar: options.useMyanmarText)

                // Holidays & Thingyan
                let holidays = Holidays.holidays(for: mm)
                for h in holidays {
                    if h.isThingyan && !options.includeThingyan { continue }
                    if !h.isThingyan && !options.includeHolidays { continue }
                    let summary = options.useMyanmarText ? h.title.my : h.title.en
                    let uid = "mycal-holiday-\(g.year)\(twoDigits(g.month))\(twoDigits(g.day))-\(h.title.en.lowercased().filter(\.isLetter))@mycal.app"
                    addEvent(uid: uid, date: g, summary: summary, description: desc)
                }

                // Full & New Moon
                if options.includeFullNewMoon && (mm.moonPhase == .full || mm.moonPhase == .new) {
                    let phaseLabel = options.useMyanmarText
                        ? "\(mm.month.localized.my) \(mm.moonPhase.localized.my)"
                        : "\(mm.month.localized.en) \(mm.moonPhase.localized.en)"
                    let uid = "mycal-moon-\(mm.moonPhase.rawValue)-\(g.year)\(twoDigits(g.month))\(twoDigits(g.day))@mycal.app"
                    addEvent(uid: uid, date: g, summary: phaseLabel, description: desc)
                }

                // Sabbath
                if options.includeSabbath && Almanac.sabbathStatus(for: mm) == .sabbath {
                    let summary = options.useMyanmarText ? "ဥပုသ်နေ့" : "Myanmar Sabbath (Uposatha)"
                    let uid = "mycal-sabbath-\(g.year)\(twoDigits(g.month))\(twoDigits(g.day))@mycal.app"
                    addEvent(uid: uid, date: g, summary: summary, description: desc)
                }

                // Personal Lunar Events
                for event in options.lunarEvents where event.matches(mm) {
                    let uid = "mycal-lunar-\(event.id.uuidString)-\(g.year)\(twoDigits(g.month))\(twoDigits(g.day))@mycal.app"
                    let eventDesc = event.notes.isEmpty ? desc : "\(event.notes)\n\(desc)"
                    addEvent(uid: uid, date: g, summary: event.title, description: eventDesc)
                }
            }
        }

        lines.append("END:VCALENDAR")
        return lines.joined(separator: "\r\n") + "\r\n"
    }

    private static func myanmarDescription(_ mm: MyanmarDate, useMyanmar: Bool) -> String {
        if useMyanmar {
            return "\(mm.month.localized.my) \(mm.moonPhase.localized.my) \(Numerals.toMyanmar(mm.fortnightDay)) ရက် · မြန်မာသက္ကရာဇ် \(Numerals.toMyanmar(mm.year))"
        } else {
            return "\(mm.month.localized.en) \(mm.moonPhase.localized.en) \(mm.fortnightDay), \(mm.year) ME"
        }
    }

    private static func formatAllDayDate(_ g: GregorianDate) -> String {
        "\(g.year)\(twoDigits(g.month))\(twoDigits(g.day))"
    }

    private static func twoDigits(_ value: Int) -> String {
        String(format: "%02d", value)
    }

    private static func formatUTCStamp(_ date: Date) -> String {
        let df = DateFormatter()
        df.calendar = Calendar(identifier: .gregorian)
        df.locale = Locale(identifier: "en_US_POSIX")
        df.timeZone = TimeZone(secondsFromGMT: 0)
        df.dateFormat = "yyyyMMdd'T'HHmmss'Z'"
        return df.string(from: date)
    }

    private static func escapeICS(_ value: String) -> String {
        value
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: ";", with: "\\;")
            .replacingOccurrences(of: ",", with: "\\,")
            .replacingOccurrences(of: "\r\n", with: "\\n")
            .replacingOccurrences(of: "\n", with: "\\n")
    }
}
