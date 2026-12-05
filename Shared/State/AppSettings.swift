import Foundation
import SwiftUI

public enum SharedSuite {
    public static let appGroupID: String = {
        #if os(macOS)
        if let configured = Bundle.main.object(forInfoDictionaryKey: "MyCalAppGroupID") as? String,
           !configured.isEmpty, !configured.hasPrefix(".") {
            return configured
        }
        #endif
        return "group.com.aungmyokyaw.mycal"
    }()

    public nonisolated(unsafe) static let defaults: UserDefaults = {
        guard FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupID) != nil else {
            return .standard
        }
        return UserDefaults(suiteName: appGroupID) ?? .standard
    }()
}

@MainActor
@Observable
public final class AppSettings {
    public static let shared = AppSettings()

    private let defaults = SharedSuite.defaults

    public var language: AppLanguage {
        didSet { defaults.set(language.rawValue, forKey: "language") }
    }

    public var numerals: NumeralStyle {
        didSet { defaults.set(numerals.rawValue, forKey: "numerals") }
    }

    public var theme: AppTheme {
        didSet { defaults.set(theme.rawValue, forKey: "theme") }
    }

    public var overlayAppleEvents: Bool {
        didSet { defaults.set(overlayAppleEvents, forKey: "overlayAppleEvents") }
    }

    public var visibleCalendarIDs: Set<String> {
        didSet { defaults.set(Array(visibleCalendarIDs), forKey: "visibleCalendarIDs") }
    }

    public var sabbathEveReminderEnabled: Bool {
        didSet { defaults.set(sabbathEveReminderEnabled, forKey: "sabbathEveReminderEnabled") }
    }

    public var sabbathEveHour: Int {
        didSet { defaults.set(sabbathEveHour, forKey: "sabbathEveHour") }
    }

    public var sabbathEveMinute: Int {
        didSet { defaults.set(sabbathEveMinute, forKey: "sabbathEveMinute") }
    }

    public var sabbathDayReminderEnabled: Bool {
        didSet { defaults.set(sabbathDayReminderEnabled, forKey: "sabbathDayReminderEnabled") }
    }

    public var sabbathDayHour: Int {
        didSet { defaults.set(sabbathDayHour, forKey: "sabbathDayHour") }
    }

    public var sabbathDayMinute: Int {
        didSet { defaults.set(sabbathDayMinute, forKey: "sabbathDayMinute") }
    }

    public var publicHolidaysReminderEnabled: Bool {
        didSet { defaults.set(publicHolidaysReminderEnabled, forKey: "publicHolidaysReminderEnabled") }
    }

    public var fullNewMoonReminderEnabled: Bool {
        didSet { defaults.set(fullNewMoonReminderEnabled, forKey: "fullNewMoonReminderEnabled") }
    }

    public var thingyanReminderEnabled: Bool {
        didSet { defaults.set(thingyanReminderEnabled, forKey: "thingyanReminderEnabled") }
    }

    public var lunarEventsReminderEnabled: Bool {
        didSet { defaults.set(lunarEventsReminderEnabled, forKey: "lunarEventsReminderEnabled") }
    }

    public var cachedTodayEventCount: Int {
        didSet { defaults.set(cachedTodayEventCount, forKey: "cachedTodayEventCount") }
    }

    public var preferredColorScheme: ColorScheme? {
        switch theme {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }

    public var sabbathEveTimeDate: Date {
        get { Calendar.gregorianCivil.date(bySettingHour: sabbathEveHour, minute: sabbathEveMinute, second: 0, of: Date()) ?? Date() }
        set {
            let c = Calendar.gregorianCivil.dateComponents([.hour, .minute], from: newValue)
            sabbathEveHour = c.hour ?? 19
            sabbathEveMinute = c.minute ?? 0
        }
    }

    public var sabbathDayTimeDate: Date {
        get { Calendar.gregorianCivil.date(bySettingHour: sabbathDayHour, minute: sabbathDayMinute, second: 0, of: Date()) ?? Date() }
        set {
            let c = Calendar.gregorianCivil.dateComponents([.hour, .minute], from: newValue)
            sabbathDayHour = c.hour ?? 7
            sabbathDayMinute = c.minute ?? 0
        }
    }

    public func isCalendarVisible(_ id: String) -> Bool {
        visibleCalendarIDs.isEmpty || visibleCalendarIDs.contains(id)
    }

    public func setCalendarVisible(_ id: String, enabled: Bool, allIDs: [String]) {
        var current = visibleCalendarIDs.isEmpty ? Set(allIDs) : visibleCalendarIDs
        if enabled { current.insert(id) } else { current.remove(id) }
        visibleCalendarIDs = current
    }

    private init() {
        let langRaw = defaults.string(forKey: "language") ?? AppLanguage.myanmar.rawValue
        self.language = AppLanguage(rawValue: langRaw) ?? .myanmar

        let numRaw = defaults.string(forKey: "numerals") ?? NumeralStyle.myanmar.rawValue
        self.numerals = NumeralStyle(rawValue: numRaw) ?? .myanmar

        let themeRaw = defaults.string(forKey: "theme") ?? AppTheme.system.rawValue
        self.theme = AppTheme(rawValue: themeRaw) ?? .system

        if defaults.object(forKey: "overlayAppleEvents") == nil {
            self.overlayAppleEvents = true
        } else {
            self.overlayAppleEvents = defaults.bool(forKey: "overlayAppleEvents")
        }

        let ids = defaults.stringArray(forKey: "visibleCalendarIDs") ?? []
        self.visibleCalendarIDs = Set(ids)

        if defaults.object(forKey: "sabbathEveReminderEnabled") == nil {
            self.sabbathEveReminderEnabled = true
        } else {
            self.sabbathEveReminderEnabled = defaults.bool(forKey: "sabbathEveReminderEnabled")
        }

        self.sabbathEveHour = defaults.object(forKey: "sabbathEveHour") == nil ? 19 : defaults.integer(forKey: "sabbathEveHour")
        self.sabbathEveMinute = defaults.integer(forKey: "sabbathEveMinute")

        if defaults.object(forKey: "sabbathDayReminderEnabled") == nil {
            self.sabbathDayReminderEnabled = true
        } else {
            self.sabbathDayReminderEnabled = defaults.bool(forKey: "sabbathDayReminderEnabled")
        }

        self.sabbathDayHour = defaults.object(forKey: "sabbathDayHour") == nil ? 7 : defaults.integer(forKey: "sabbathDayHour")
        self.sabbathDayMinute = defaults.integer(forKey: "sabbathDayMinute")

        if defaults.object(forKey: "publicHolidaysReminderEnabled") == nil {
            self.publicHolidaysReminderEnabled = true
        } else {
            self.publicHolidaysReminderEnabled = defaults.bool(forKey: "publicHolidaysReminderEnabled")
        }

        if defaults.object(forKey: "fullNewMoonReminderEnabled") == nil {
            self.fullNewMoonReminderEnabled = true
        } else {
            self.fullNewMoonReminderEnabled = defaults.bool(forKey: "fullNewMoonReminderEnabled")
        }

        if defaults.object(forKey: "thingyanReminderEnabled") == nil {
            self.thingyanReminderEnabled = true
        } else {
            self.thingyanReminderEnabled = defaults.bool(forKey: "thingyanReminderEnabled")
        }

        if defaults.object(forKey: "lunarEventsReminderEnabled") == nil {
            self.lunarEventsReminderEnabled = true
        } else {
            self.lunarEventsReminderEnabled = defaults.bool(forKey: "lunarEventsReminderEnabled")
        }

        self.cachedTodayEventCount = defaults.integer(forKey: "cachedTodayEventCount")
    }
}
