import Foundation

public struct LocalizedText: Sendable, Equatable, Hashable, Codable {
    public let en: String
    public let my: String

    public init(en: String, my: String) {
        self.en = en
        self.my = my
    }
}

public enum MoonPhase: Int, Sendable, Equatable, Hashable, CaseIterable, Codable {
    case waxing = 0
    case full = 1
    case waning = 2
    case new = 3

    public var localized: LocalizedText {
        switch self {
        case .waxing: return LocalizedText(en: "Waxing", my: "လဆန်း")
        case .full: return LocalizedText(en: "Full Moon", my: "လပြည့်")
        case .waning: return LocalizedText(en: "Waning", my: "လပြည့်ကျော်")
        case .new: return LocalizedText(en: "New Moon", my: "လကွယ်")
        }
    }
}

public enum MyanmarMonthKind: Int, Sendable, Equatable, Hashable, CaseIterable, Codable {
    case firstWaso = 0
    case tagu = 1
    case kason = 2
    case nayon = 3
    case waso = 4
    case wagaung = 5
    case tawthalin = 6
    case thadingyut = 7
    case tazaungmon = 8
    case nadaw = 9
    case pyatho = 10
    case tabodwe = 11
    case tabaung = 12
    case secondWaso = 13

    public var localized: LocalizedText {
        switch self {
        case .firstWaso: return LocalizedText(en: "First Waso", my: "ပဝါဆို")
        case .tagu: return LocalizedText(en: "Tagu", my: "တန်ခူး")
        case .kason: return LocalizedText(en: "Kason", my: "ကဆုန်")
        case .nayon: return LocalizedText(en: "Nayon", my: "နယုန်")
        case .waso: return LocalizedText(en: "Waso", my: "ဝါဆို")
        case .wagaung: return LocalizedText(en: "Wagaung", my: "ဝါခေါင်")
        case .tawthalin: return LocalizedText(en: "Tawthalin", my: "တော်သလင်း")
        case .thadingyut: return LocalizedText(en: "Thadingyut", my: "သီတင်းကျွတ်")
        case .tazaungmon: return LocalizedText(en: "Tazaungmon", my: "တန်ဆောင်မုန်း")
        case .nadaw: return LocalizedText(en: "Nadaw", my: "နတ်တော်")
        case .pyatho: return LocalizedText(en: "Pyatho", my: "ပြာသို")
        case .tabodwe: return LocalizedText(en: "Tabodwe", my: "တပို့တွဲ")
        case .tabaung: return LocalizedText(en: "Tabaung", my: "တပေါင်း")
        case .secondWaso: return LocalizedText(en: "Second Waso", my: "ဒုဝါဆို")
        }
    }
}

public struct WatatYearInfo: Sendable, Equatable, Hashable {
    public let era: Int
    public let excessDays: Double
    public let isWatatYear: Bool
    public let isBigWatat: Bool
    public let nearestWatatYear: Int
    public let nearestWasoJDN: Int
}

public struct MyanmarDate: Sendable, Equatable, Hashable {
    public let year: Int
    public let buddhistEraYear: Int
    public let month: MyanmarMonthKind
    public let monthLength: Int
    public let monthDay: Int
    public let fortnightDay: Int
    public let moonPhase: MoonPhase
    public let weekdayIndex: Int
    public let isWatatYear: Bool
    public let isBigWatat: Bool
    public let julianDay: Int
    public let gregorian: GregorianDate

    public var weekday: LocalizedText {
        CalendarEngine.weekdayNames[weekdayIndex]
    }
}

public struct ThingyanInfo: Sendable, Equatable, Hashable {
    public let myanmarYear: Int
    public let akyo: GregorianDate
    public let akya: GregorianDate
    public let akyat: [GregorianDate]
    public let atat: GregorianDate
    public let newYearDay: GregorianDate
    public let akyaTime: Date
    public let atatTime: Date
}

public enum SabbathStatus: Sendable, Equatable, Hashable {
    case none
    case sabbath
    case sabbathEve

    public var localized: LocalizedText? {
        switch self {
        case .none: return nil
        case .sabbath: return LocalizedText(en: "Sabbath", my: "ဥပုသ်နေ့")
        case .sabbathEve: return LocalizedText(en: "Sabbath Eve", my: "အဖိတ်နေ့")
        }
    }
}

public struct AlmanacInfo: Sendable, Equatable, Hashable {
    public let sabbath: SabbathStatus
    public let isYatyaza: Bool
    public let isPyathada: Bool
    public let dayQuality: LocalizedText
    public let nagahle: LocalizedText
}

public struct MyanmarHoliday: Sendable, Equatable, Hashable, Identifiable {
    public var id: String { "\(title.en)-\(date.year)-\(date.month)-\(date.day)" }
    public let date: GregorianDate
    public let title: LocalizedText
    public let isThingyan: Bool
}

public struct BaydinProfile: Sendable, Equatable, Hashable {
    public let maharbote: LocalizedText
    public let myanmarWeekday: LocalizedText
    public let myanmarAnimal: LocalizedText
    public let chineseZodiac: LocalizedText
    public let westernZodiac: LocalizedText
    public let numerologyRoot: Int
    public let numerologyWords: String
}
