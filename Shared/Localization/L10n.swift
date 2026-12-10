import Foundation
import MyCalCore

public enum AppLanguage: String, CaseIterable, Sendable, Codable {
    case myanmar = "my"
    case english = "en"

    public var displayName: String {
        switch self {
        case .myanmar: return "မြန်မာ (Myanmar)"
        case .english: return "English"
        }
    }

    public var shortLabel: String {
        switch self {
        case .myanmar: return "မြန်မာ"
        case .english: return "EN"
        }
    }
}

public enum NumeralStyle: String, CaseIterable, Sendable, Codable {
    case myanmar = "my"
    case western = "en"

    public var displayName: String {
        switch self {
        case .myanmar: return "မြန်မာ (၁၂၃)"
        case .western: return "Western (123)"
        }
    }
}

public enum AppTheme: String, CaseIterable, Sendable, Codable {
    case light = "light"
    case dark = "dark"
    case system = "system"

    public var displayName: String {
        switch self {
        case .light: return "Light (Default)"
        case .dark: return "Dark"
        case .system: return "System (Adaptive)"
        }
    }
}

public enum L10n {
    public static func formatNumber(_ value: Int, numerals: NumeralStyle) -> String {
        numerals == .myanmar ? Numerals.toMyanmar(value) : String(value)
    }

    public static func formatNumber(_ string: String, numerals: NumeralStyle) -> String {
        numerals == .myanmar ? Numerals.toMyanmar(string) : Numerals.toWestern(string)
    }

    public static func text(_ localized: LocalizedText, language: AppLanguage) -> String {
        language == .myanmar ? localized.my : localized.en
    }

    public static func moonPhase(_ phase: MoonPhase, language: AppLanguage) -> String {
        text(phase.localized, language: language)
    }

    public static func monthName(_ month: MyanmarMonthKind, language: AppLanguage) -> String {
        text(month.localized, language: language)
    }

    public static func sabbathBadge(_ status: SabbathStatus, language: AppLanguage) -> String {
        switch status {
        case .none: return ""
        case .sabbath: return language == .myanmar ? "ဥပုသ်" : "Sabbath"
        case .sabbathEve: return language == .myanmar ? "အဖိတ်" : "Sabbath Eve"
        }
    }

    public static func fullMyanmarDateString(_ mm: MyanmarDate, language: AppLanguage, numerals: NumeralStyle) -> String {
        let monthStr = monthName(mm.month, language: language)
        let phaseStr = moonPhase(mm.moonPhase, language: language)
        let dayNum = formatNumber(mm.fortnightDay, numerals: numerals)
        if language == .myanmar {
            if mm.moonPhase == .full || mm.moonPhase == .new {
                return "\(monthStr) \(phaseStr)"
            }
            return "\(monthStr) \(phaseStr) \(dayNum) ရက်"
        } else {
            if mm.moonPhase == .full || mm.moonPhase == .new {
                return "\(monthStr) \(phaseStr)"
            }
            return "\(monthStr) \(phaseStr) \(dayNum)"
        }
    }

    public static func yearEraLine(_ mm: MyanmarDate, language: AppLanguage, numerals: NumeralStyle) -> String {
        let me = formatNumber(mm.year, numerals: numerals)
        let be = formatNumber(mm.buddhistEraYear, numerals: numerals)
        if language == .myanmar {
            return "မြန်မာသက္ကရာဇ် \(me) · သာသနာနှစ် \(be)"
        } else {
            return "ME \(me) · BE \(be)"
        }
    }

    // MARK: - UI Chrome
    public static func today(_ lang: AppLanguage) -> String { lang == .myanmar ? "ယနေ့" : "Today" }
    public static func calendarTab(_ lang: AppLanguage) -> String { lang == .myanmar ? "ပြက္ခဒိန်" : "Calendar" }
    public static func converterTab(_ lang: AppLanguage) -> String { lang == .myanmar ? "ပြောင်းလဲ" : "Converter" }
    public static func settingsTab(_ lang: AppLanguage) -> String { lang == .myanmar ? "ဆက်တင်" : "Settings" }
    public static func monthTab(_ lang: AppLanguage) -> String { lang == .myanmar ? "လ" : "Month" }
    public static func yearTab(_ lang: AppLanguage) -> String { lang == .myanmar ? "နှစ်" : "Year" }
    public static func baydinTab(_ lang: AppLanguage) -> String { lang == .myanmar ? "ဗေဒင်" : "Baydin" }
    public static func appleEvents(_ lang: AppLanguage) -> String { lang == .myanmar ? "Apple ပြက္ခဒိန် အစီအစဉ်များ" : "Apple Calendar Events" }
    public static func almanacAndBaydin(_ lang: AppLanguage) -> String { lang == .myanmar ? "ပြက္ခဒိန်နှင့် ဗေဒင်" : "Almanac & Baydin" }
    public static func thingyanCountdown(_ lang: AppLanguage) -> String { lang == .myanmar ? "သင်္ကြန် ရေတွက်မှု" : "Thingyan Countdown" }
    public static func upcomingSabbath(_ lang: AppLanguage) -> String { lang == .myanmar ? "လာမည့် ဥပုသ်နှင့် ရုံးပိတ်ရက်များ" : "Upcoming Sabbath & Holidays" }
    public static func addEvent(_ lang: AppLanguage) -> String { lang == .myanmar ? "အစီအစဉ်ထည့်ရန်" : "Add Event" }
    public static func cancel(_ lang: AppLanguage) -> String { lang == .myanmar ? "မလုပ်တော့ပါ" : "Cancel" }
    public static func openMyCal(_ lang: AppLanguage) -> String { lang == .myanmar ? "MyCal ဖွင့်ရန်" : "Open MyCal" }
}
