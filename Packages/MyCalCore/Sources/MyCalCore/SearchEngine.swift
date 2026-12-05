import Foundation

public enum CalendarSearchCategory: String, Sendable, Equatable, Hashable {
    case holiday
    case myanmarDate
    case gregorianDate
    case lunarEvent
}

public struct CalendarSearchResult: Identifiable, Sendable, Equatable, Hashable {
    public let id: String
    public let date: GregorianDate
    public let myanmarDate: MyanmarDate
    public let title: LocalizedText
    public let subtitle: LocalizedText
    public let category: CalendarSearchCategory

    public init(
        id: String,
        date: GregorianDate,
        myanmarDate: MyanmarDate,
        title: LocalizedText,
        subtitle: LocalizedText,
        category: CalendarSearchCategory
    ) {
        self.id = id
        self.date = date
        self.myanmarDate = myanmarDate
        self.title = title
        self.subtitle = subtitle
        self.category = category
    }
}

public enum CalendarSearch {
    public static func search(
        query: String,
        aroundYear: Int,
        lunarEvents: [LunarEvent] = [],
        limit: Int = 40
    ) -> [CalendarSearchResult] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }

        let normalized = Numerals.toWestern(trimmed).lowercased()
        let years = Array((aroundYear - 1)...(aroundYear + 2))
        var results: [CalendarSearchResult] = []
        var seenIDs = Set<String>()

        func appendUnique(_ item: CalendarSearchResult) {
            if seenIDs.insert(item.id).inserted {
                results.append(item)
            }
        }

        // 1. Direct Gregorian date parsing (YYYY-MM-DD, DD/MM/YYYY, MMM d yyyy, etc.)
        if let parsedGregorian = parseGregorianQuery(trimmed) {
            let mm = CalendarEngine.myanmarDate(from: parsedGregorian)
            let gStr = formatGregorian(parsedGregorian)
            appendUnique(CalendarSearchResult(
                id: "greg-\(parsedGregorian.year)-\(parsedGregorian.month)-\(parsedGregorian.day)",
                date: parsedGregorian,
                myanmarDate: mm,
                title: LocalizedText(en: gStr, my: gStr),
                subtitle: myanmarDateSubtitle(mm),
                category: .gregorianDate
            ))
        }

        // 2. Personal Lunar Events
        for event in lunarEvents where results.count < limit {
            if event.title.lowercased().contains(normalized) ||
                event.notes.lowercased().contains(normalized) ||
                event.myanmarMonth.localized.en.lowercased().contains(normalized) ||
                event.myanmarMonth.localized.my.contains(trimmed) {
                for year in years {
                    for g in event.occurrences(inGregorianYear: year) {
                        let mm = CalendarEngine.myanmarDate(from: g)
                        appendUnique(CalendarSearchResult(
                            id: "lunar-\(event.id.uuidString)-\(g.year)-\(g.month)-\(g.day)",
                            date: g,
                            myanmarDate: mm,
                            title: LocalizedText(en: event.title, my: event.title),
                            subtitle: myanmarDateSubtitle(mm),
                            category: .lunarEvent
                        ))
                    }
                }
            }
        }

        // 3. Myanmar Month / Phase / Year queries
        let matchedMonths = MyanmarMonthKind.allCases.filter { kind in
            kind.localized.en.lowercased().contains(normalized) ||
            kind.localized.my.contains(trimmed)
        }
        let wantsFull = normalized.contains("full") || trimmed.contains("လပြည့်")
        let wantsNew = normalized.contains("new") || trimmed.contains("လကွယ်")
        let wantsWaxing = normalized.contains("wax") || trimmed.contains("လဆန်း")
        let wantsWaning = normalized.contains("wan") || trimmed.contains("လပြည့်ကျော်") || trimmed.contains("လပြည့်ကျော်")

        let extractedDay = extractDayNumber(from: normalized)
        let extractedYear = extractFourDigitNumber(from: normalized)

        if !matchedMonths.isEmpty || wantsFull || wantsNew {
            let targetMyanmarYears: [Int]
            if let y = extractedYear, y >= 1200, y <= 1600 {
                targetMyanmarYears = [y]
            } else {
                let approxMMYear = aroundYear - 638
                targetMyanmarYears = [approxMMYear - 1, approxMMYear, approxMMYear + 1, approxMMYear + 2]
            }

            let targetMonths = matchedMonths.isEmpty ? MyanmarMonthKind.allCases.filter { $0 != .firstWaso && $0 != .secondWaso } : matchedMonths

            let targetPhase: MoonPhase
            if wantsNew {
                targetPhase = .new
            } else if wantsWaxing {
                targetPhase = .waxing
            } else if wantsWaning {
                targetPhase = .waning
            } else {
                targetPhase = .full
            }

            let targetDay = extractedDay ?? ((targetPhase == .waxing || targetPhase == .waning) ? 1 : 15)

            for mYear in targetMyanmarYears {
                for mKind in targetMonths {
                    if results.count >= limit { break }
                    let g = CalendarEngine.gregorianDate(
                        myanmarYear: mYear,
                        month: mKind,
                        moonPhase: targetPhase,
                        fortnightDay: targetDay
                    )
                    let mm = CalendarEngine.myanmarDate(from: g)
                    appendUnique(CalendarSearchResult(
                        id: "mm-\(g.year)-\(g.month)-\(g.day)",
                        date: g,
                        myanmarDate: mm,
                        title: myanmarDateSubtitle(mm),
                        subtitle: LocalizedText(en: formatGregorian(g), my: formatGregorian(g)),
                        category: .myanmarDate
                    ))
                }
            }
        }

        // 4. Scan holidays across years
        for year in years {
            if results.count >= limit { break }
            let startJDN = JulianDate.gregorianToJulian(year: year, month: 1, day: 1)
            let endJDN = JulianDate.gregorianToJulian(year: year, month: 12, day: 31)
            for jdn in startJDN...endJDN {
                if results.count >= limit { break }
                let mm = CalendarEngine.myanmarDate(fromJDN: jdn)
                let holidays = Holidays.holidays(for: mm)
                for h in holidays {
                    let matchEN = h.title.en.lowercased().contains(normalized)
                    let matchMY = h.title.my.contains(trimmed)
                    let matchMonthEN = mm.month.localized.en.lowercased().contains(normalized)
                    let matchMonthMY = mm.month.localized.my.contains(trimmed)
                    if matchEN || matchMY || matchMonthEN || matchMonthMY {
                        appendUnique(CalendarSearchResult(
                            id: "hol-\(h.id)",
                            date: mm.gregorian,
                            myanmarDate: mm,
                            title: h.title,
                            subtitle: LocalizedText(
                                en: "\(formatGregorian(mm.gregorian)) · \(mm.month.localized.en) \(mm.moonPhase.localized.en)",
                                my: "\(formatGregorian(mm.gregorian)) · \(mm.month.localized.my) \(mm.moonPhase.localized.my)"
                            ),
                            category: .holiday
                        ))
                    }
                }
            }
        }

        return Array(results.prefix(limit))
    }

    private static func myanmarDateSubtitle(_ mm: MyanmarDate) -> LocalizedText {
        let enDay = (mm.moonPhase == .full || mm.moonPhase == .new)
            ? "\(mm.month.localized.en) \(mm.moonPhase.localized.en), \(mm.year) ME"
            : "\(mm.month.localized.en) \(mm.moonPhase.localized.en) \(mm.fortnightDay), \(mm.year) ME"
        let myDayNum = Numerals.toMyanmar(mm.fortnightDay)
        let myYear = Numerals.toMyanmar(mm.year)
        let myDay = (mm.moonPhase == .full || mm.moonPhase == .new)
            ? "\(mm.month.localized.my) \(mm.moonPhase.localized.my) · \(myYear)"
            : "\(mm.month.localized.my) \(mm.moonPhase.localized.my) \(myDayNum) ရက် · \(myYear)"
        return LocalizedText(en: enDay, my: myDay)
    }

    private static func formatGregorian(_ g: GregorianDate) -> String {
        let months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
        let mName = (g.month >= 1 && g.month <= 12) ? months[g.month - 1] : "\(g.month)"
        return "\(mName) \(g.day), \(g.year)"
    }

    private static func parseGregorianQuery(_ raw: String) -> GregorianDate? {
        let formats = ["yyyy-MM-dd", "yyyy/MM/dd", "dd/MM/yyyy", "MM/dd/yyyy", "MMM d yyyy", "MMMM d yyyy", "d MMM yyyy"]
        let df = DateFormatter()
        df.calendar = Calendar.gregorianCivil
        df.locale = Locale(identifier: "en_US_POSIX")
        for fmt in formats {
            df.dateFormat = fmt
            if let date = df.date(from: raw) {
                return GregorianDate(date: date, calendar: .gregorianCivil)
            }
        }
        return nil
    }

    private static func extractFourDigitNumber(from text: String) -> Int? {
        let tokens = text.split { !$0.isNumber }
        for tok in tokens {
            if tok.count == 4, let val = Int(tok) {
                return val
            }
        }
        return nil
    }

    private static func extractDayNumber(from text: String) -> Int? {
        let tokens = text.split { !$0.isNumber }
        for tok in tokens {
            if tok.count <= 2, let val = Int(tok), val >= 1, val <= 15 {
                return val
            }
        }
        return nil
    }
}
