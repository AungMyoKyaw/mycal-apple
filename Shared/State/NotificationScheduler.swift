#if !os(watchOS)
import Foundation
import UserNotifications
import MyCalCore

@MainActor
public final class NotificationScheduler {
    public static let shared = NotificationScheduler()
    private let center = UNUserNotificationCenter.current()
    private let maxNotifications = 45

    private init() {}

    public func requestPermissionAndSync(settings: AppSettings) async {
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            if granted {
                await syncRollingSchedule(settings: settings)
            }
        } catch {
            // Silent fallback: app remains 100% functional without notifications.
        }
    }

    public func syncRollingSchedule(settings: AppSettings) async {
        let auth = await center.notificationSettings()
        guard auth.authorizationStatus == .authorized || auth.authorizationStatus == .provisional else {
            return
        }

        center.removeAllPendingNotificationRequests()

        let cal = Calendar.gregorianCivil
        let today = GregorianDate(date: Date(), calendar: cal)
        let startJDN = JulianDate.gregorianToJulian(today)
        let personalEvents = LunarEventStore.shared.events.filter(\.reminderEnabled)
        var scheduledCount = 0

        for offset in 0..<180 {
            if scheduledCount >= maxNotifications { break }
            let jdn = startJDN + offset
            let mm = CalendarEngine.myanmarDate(fromJDN: jdn)
            let g = mm.gregorian

            let sabbath = Almanac.sabbathStatus(for: mm)
            if sabbath == .sabbathEve && settings.sabbathEveReminderEnabled {
                if scheduleNotification(
                    id: "sabbath-eve-\(g.year)-\(g.month)-\(g.day)",
                    title: settings.language == .myanmar ? "မနက်ဖြန် ဥပုသ်နေ့ (အဖိတ်နေ့)" : "Tomorrow is Sabbath (Sabbath Eve)",
                    body: L10n.fullMyanmarDateString(mm, language: settings.language, numerals: settings.numerals),
                    gregorian: g,
                    hour: settings.sabbathEveHour,
                    minute: settings.sabbathEveMinute
                ) {
                    scheduledCount += 1
                }
            } else if sabbath == .sabbath && settings.sabbathDayReminderEnabled {
                if scheduleNotification(
                    id: "sabbath-day-\(g.year)-\(g.month)-\(g.day)",
                    title: settings.language == .myanmar ? "ယနေ့ ဥပုသ်နေ့" : "Today is Myanmar Sabbath",
                    body: L10n.fullMyanmarDateString(mm, language: settings.language, numerals: settings.numerals),
                    gregorian: g,
                    hour: settings.sabbathDayHour,
                    minute: settings.sabbathDayMinute
                ) {
                    scheduledCount += 1
                }
            }

            if settings.fullNewMoonReminderEnabled && (mm.moonPhase == .full || mm.moonPhase == .new) && scheduledCount < maxNotifications {
                let phaseTitle = "\(L10n.monthName(mm.month, language: settings.language)) \(L10n.moonPhase(mm.moonPhase, language: settings.language))"
                if scheduleNotification(
                    id: "moon-\(mm.moonPhase.rawValue)-\(g.year)-\(g.month)-\(g.day)",
                    title: phaseTitle,
                    body: L10n.yearEraLine(mm, language: settings.language, numerals: settings.numerals),
                    gregorian: g,
                    hour: 7,
                    minute: 30
                ) {
                    scheduledCount += 1
                }
            }

            let holidays = Holidays.holidays(for: mm)
            if let holiday = holidays.first, scheduledCount < maxNotifications {
                let shouldSchedule = (holiday.isThingyan && settings.thingyanReminderEnabled) ||
                    (!holiday.isThingyan && settings.publicHolidaysReminderEnabled)
                if shouldSchedule {
                    if scheduleNotification(
                        id: "holiday-\(g.year)-\(g.month)-\(g.day)",
                        title: L10n.text(holiday.title, language: settings.language),
                        body: L10n.fullMyanmarDateString(mm, language: settings.language, numerals: settings.numerals),
                        gregorian: g,
                        hour: 8,
                        minute: 0
                    ) {
                        scheduledCount += 1
                    }
                }
            }

            if settings.lunarEventsReminderEnabled {
                for event in personalEvents where event.matches(mm) {
                    if scheduledCount >= maxNotifications { break }
                    if scheduleNotification(
                        id: "lunar-event-\(event.id.uuidString)-\(g.year)-\(g.month)-\(g.day)",
                        title: event.title,
                        body: L10n.fullMyanmarDateString(mm, language: settings.language, numerals: settings.numerals),
                        gregorian: g,
                        hour: 8,
                        minute: 30
                    ) {
                        scheduledCount += 1
                    }
                }
            }
        }
    }

    @discardableResult
    private func scheduleNotification(
        id: String,
        title: String,
        body: String,
        gregorian: GregorianDate,
        hour: Int,
        minute: Int
    ) -> Bool {
        var comps = DateComponents()
        comps.year = gregorian.year
        comps.month = gregorian.month
        comps.day = gregorian.day
        comps.hour = hour
        comps.minute = minute

        guard let fireDate = Calendar.gregorianCivil.date(from: comps), fireDate > Date() else {
            return false
        }

        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        center.add(request)
        return true
    }
}
#endif
