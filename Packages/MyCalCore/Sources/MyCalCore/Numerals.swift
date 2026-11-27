import Foundation

public enum Numerals {
    public static let myanmarDigits: [Character] = ["၀", "၁", "၂", "၃", "၄", "၅", "၆", "၇", "၈", "၉"]

    private static let burmeseWords = [
        "သုည", "တစ်", "နှစ်", "သုံး", "လေး",
        "ငါး", "ခြောက်", "ခုနှစ်", "ရှစ်", "ကိုး"
    ]

    private static let placeValues = [
        "ကုဋေ", "သန်း", "သိန်း", "သောင်း", "ထောင်", "ရာ", "ဆယ်", ""
    ]

    public static func toMyanmar(_ value: Int) -> String {
        toMyanmar(String(value))
    }

    public static func toMyanmar(_ string: String) -> String {
        var result = ""
        result.reserveCapacity(string.count)
        for ch in string {
            if let ascii = ch.asciiValue, ascii >= 48, ascii <= 57 {
                result.append(myanmarDigits[Int(ascii - 48)])
            } else {
                result.append(ch)
            }
        }
        return result
    }

    public static func toWestern(_ string: String) -> String {
        var result = ""
        result.reserveCapacity(string.count)
        for ch in string {
            if let idx = myanmarDigits.firstIndex(of: ch) {
                result.append(String(idx))
            } else {
                result.append(ch)
            }
        }
        return result
    }

    public static func localize(_ value: Int) -> LocalizedText {
        LocalizedText(en: String(value), my: toMyanmar(value))
    }

    /// Convert integer to Burmese words (matches mycal `numFormat`).
    public static func toBurmeseWords(_ num: Int) -> String {
        if num == 0 { return burmeseWords[0] }
        let digits = Array(String(abs(num)))
        let offset = placeValues.count - digits.count
        var parts: [String] = []
        for (i, ch) in digits.enumerated() {
            guard let d = Int(String(ch)), d > 0 else { continue }
            let word = burmeseWords[d]
            let placeIdx = offset + i
            let place = (placeIdx >= 0 && placeIdx < placeValues.count) ? placeValues[placeIdx] : ""
            parts.append(word + place)
        }
        return (num < 0 ? "အနှုတ် " : "") + parts.joined(separator: " ")
    }
}
