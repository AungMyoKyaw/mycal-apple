#if !os(watchOS)
import Foundation
import EventKit
import WidgetKit
import MyCalCore

public struct CalendarEventItem: Identifiable, Sendable {
    public let id: String
    public let title: String
    public let startDate: Date
    public let endDate: Date
    public let isAllDay: Bool
    public let calendarTitle: String
    public let calendarIdentifier: String
}

@MainActor
@Observable
public final class EventKitManager {
    public static let shared = EventKitManager()

    private let store = EKEventStore()
    public private(set) var authorizationStatus: EKAuthorizationStatus = EKEventStore.authorizationStatus(for: .event)
    public private(set) var calendars: [EKCalendar] = []
    public private(set) var eventsByDayKey: [String: [CalendarEventItem]] = [:]

    private init() {
        refreshAuthorization()
    }

    public func refreshAuthorization() {
        authorizationStatus = EKEventStore.authorizationStatus(for: .event)
        if authorizationStatus == .fullAccess {
            calendars = store.calendars(for: .event)
        }
    }

    public func requestAccessIfNeeded() async {
        refreshAuthorization()
        guard authorizationStatus == .notDetermined else { return }
        do {
            let granted = try await store.requestFullAccessToEvents()
            authorizationStatus = granted ? .fullAccess : .denied
            if granted {
                calendars = store.calendars(for: .event)
            }
        } catch {
            authorizationStatus = .denied
        }
    }

    public func loadEvents(forMonthContaining date: Date, settings: AppSettings) {
        guard authorizationStatus == .fullAccess, settings.overlayAppleEvents else {
            eventsByDayKey = [:]
            return
        }

        let cal = Calendar.gregorianCivil
        guard let monthInterval = cal.dateInterval(of: .month, for: date) else { return }

        let activeCalendars: [EKCalendar]?
        if settings.visibleCalendarIDs.isEmpty {
            activeCalendars = nil
        } else {
            let filtered = calendars.filter { settings.visibleCalendarIDs.contains($0.calendarIdentifier) }
            activeCalendars = filtered.isEmpty ? nil : filtered
        }

        let predicate = store.predicateForEvents(
            withStart: monthInterval.start,
            end: monthInterval.end,
            calendars: activeCalendars
        )
        let ekEvents = store.events(matching: predicate)

        var grouped: [String: [CalendarEventItem]] = [:]
        for ev in ekEvents {
            let g = GregorianDate(date: ev.startDate, calendar: cal)
            let key = dayKey(g)
            let item = CalendarEventItem(
                id: ev.eventIdentifier ?? UUID().uuidString,
                title: ev.title ?? "",
                startDate: ev.startDate,
                endDate: ev.endDate,
                isAllDay: ev.isAllDay,
                calendarTitle: ev.calendar.title,
                calendarIdentifier: ev.calendar.calendarIdentifier
            )
            grouped[key, default: []].append(item)
        }

        eventsByDayKey = grouped

        let todayKey = dayKey(GregorianDate(date: Date(), calendar: cal))
        settings.cachedTodayEventCount = grouped[todayKey]?.count ?? 0
        WidgetCenter.shared.reloadAllTimelines()
    }

    public func events(on gregorian: GregorianDate) -> [CalendarEventItem] {
        eventsByDayKey[dayKey(gregorian)] ?? []
    }

    public func addEvent(
        title: String,
        startDate: Date,
        endDate: Date,
        calendarIdentifier: String?
    ) throws {
        let event = EKEvent(eventStore: store)
        event.title = title
        event.startDate = startDate
        event.endDate = endDate
        if let id = calendarIdentifier, let cal = calendars.first(where: { $0.calendarIdentifier == id }) {
            event.calendar = cal
        } else {
            event.calendar = store.defaultCalendarForNewEvents
        }
        try store.save(event, span: .thisEvent)
        WidgetCenter.shared.reloadAllTimelines()
    }

    private func dayKey(_ g: GregorianDate) -> String {
        "\(g.year)-\(g.month)-\(g.day)"
    }
}
#endif
