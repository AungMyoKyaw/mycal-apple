import Foundation

public enum Baydin {
    private static let maharboteSigns: [LocalizedText] = [
        LocalizedText(en: "Binga", my: "ဘင်္ဂ"),
        LocalizedText(en: "Mayana", my: "မရဏ"),
        LocalizedText(en: "Ahtun", my: "အထွန်း"),
        LocalizedText(en: "Thike", my: "သိုက်"),
        LocalizedText(en: "Raza", my: "ရာဇာ"),
        LocalizedText(en: "Puti", my: "ပုတိ"),
        LocalizedText(en: "Adhipati", my: "အဓိပတိ")
    ]

    private static let myanmarAnimals: [LocalizedText] = [
        LocalizedText(en: "Garuda", my: "ဂဠုန်"),
        LocalizedText(en: "Tiger", my: "ကျား"),
        LocalizedText(en: "Lion", my: "ခြင်္သေ့"),
        LocalizedText(en: "Tusked Elephant", my: "ဆင်"),
        LocalizedText(en: "Rat", my: "ကြွက်"),
        LocalizedText(en: "Guinea Pig", my: "ပူး"),
        LocalizedText(en: "Dragon", my: "နဂါး")
    ]

    private static let chineseZodiacs: [LocalizedText] = [
        LocalizedText(en: "Rat", my: "ကြွက်"),
        LocalizedText(en: "Ox", my: "နွား"),
        LocalizedText(en: "Tiger", my: "ကျား"),
        LocalizedText(en: "Rabbit", my: "ယုန်"),
        LocalizedText(en: "Dragon", my: "နဂါး"),
        LocalizedText(en: "Snake", my: "မြွေ"),
        LocalizedText(en: "Horse", my: "မြင်း"),
        LocalizedText(en: "Goat", my: "ဆိတ်"),
        LocalizedText(en: "Monkey", my: "မြောက်"),
        LocalizedText(en: "Rooster", my: "ကြက်"),
        LocalizedText(en: "Dog", my: "ခွေး"),
        LocalizedText(en: "Pig", my: "ဝက်")
    ]

    private static let westernZodiacLookup: [(early: (sign: LocalizedText, cutoff: Int), late: LocalizedText)] = [
        ((LocalizedText(en: "Capricorn", my: "မကာရ"), 19), LocalizedText(en: "Aquarius", my: "ကုံ")),
        ((LocalizedText(en: "Aquarius", my: "ကုံ"), 18), LocalizedText(en: "Pisces", my: "မိန်")),
        ((LocalizedText(en: "Pisces", my: "မိန်"), 20), LocalizedText(en: "Aries", my: "မိဿ")),
        ((LocalizedText(en: "Aries", my: "မိဿ"), 19), LocalizedText(en: "Taurus", my: "ပြိဿ")),
        ((LocalizedText(en: "Taurus", my: "ပြိဿ"), 20), LocalizedText(en: "Gemini", my: "မေထုန်")),
        ((LocalizedText(en: "Gemini", my: "မေထုန်"), 20), LocalizedText(en: "Cancer", my: "ကရကဋ်")),
        ((LocalizedText(en: "Cancer", my: "ကရကဋ်"), 22), LocalizedText(en: "Leo", my: "သိဟ်")),
        ((LocalizedText(en: "Leo", my: "သိဟ်"), 22), LocalizedText(en: "Virgo", my: "ကန်")),
        ((LocalizedText(en: "Virgo", my: "ကန်"), 22), LocalizedText(en: "Libra", my: "တူ")),
        ((LocalizedText(en: "Libra", my: "တူ"), 22), LocalizedText(en: "Scorpio", my: "ဗြိစ္ဆာ")),
        ((LocalizedText(en: "Scorpio", my: "ဗြိစ္ဆာ"), 21), LocalizedText(en: "Sagittarius", my: "ဓနု")),
        ((LocalizedText(en: "Sagittarius", my: "ဓနု"), 21), LocalizedText(en: "Capricorn", my: "မကာရ"))
    ]

    /// Maharbote birth sign. `weekday1Based` is 1 = Sunday ... 7 = Saturday.
    public static func maharbote(myanmarYear: Int, weekday1Based: Int) -> LocalizedText {
        let rem = myanmarYear % 7
        let start = rem == 0 ? 7 : rem
        var sequence = [start]
        for i in 0..<6 {
            var next = sequence[i] + 3
            if next > 7 { next -= 7 }
            sequence.append(next)
        }
        let idx = sequence.firstIndex(of: weekday1Based) ?? 0
        return maharboteSigns[idx]
    }

    public static func numerology(_ num: Int) -> Int {
        func sumDigits(_ n: Int) -> Int {
            String(abs(n)).compactMap { Int(String($0)) }.reduce(0, +)
        }
        var result = sumDigits(num)
        while result > 9 {
            result = sumDigits(result)
        }
        return result
    }

    public static func chineseZodiac(gregorianYear: Int) -> LocalizedText {
        let idx = ((gregorianYear - 4) % 12 + 12) % 12
        return chineseZodiacs[idx]
    }

    public static func westernZodiac(day: Int, month: Int) -> LocalizedText {
        let m = min(max(month, 1), 12) - 1
        let entry = westernZodiacLookup[m]
        return day <= entry.early.cutoff ? entry.early.sign : entry.late
    }

    public static func profile(for gregorian: GregorianDate) -> BaydinProfile {
        let mm = CalendarEngine.myanmarDate(from: gregorian)
        let weekday1 = mm.weekdayIndex + 1
        let root = numerology(gregorian.year * 10000 + gregorian.month * 100 + gregorian.day)
        return BaydinProfile(
            maharbote: maharbote(myanmarYear: mm.year, weekday1Based: weekday1),
            myanmarWeekday: mm.weekday,
            myanmarAnimal: myanmarAnimals[mm.weekdayIndex],
            chineseZodiac: chineseZodiac(gregorianYear: gregorian.year),
            westernZodiac: westernZodiac(day: gregorian.day, month: gregorian.month),
            numerologyRoot: root,
            numerologyWords: Numerals.toBurmeseWords(root)
        )
    }
}
