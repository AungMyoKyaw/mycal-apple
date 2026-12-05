#if !os(watchOS)
import Foundation
import EventKit
import SwiftUI
import WidgetKit
import MyCalCore

public struct CalendarEventItem: Identifiable, Sendable, Equatable {
    public let id: String
    public let title: String
    public let startDate: Date
    public let endDate: Date
    public let isAllDay: Bool
    public let calendarTitle: String
    public let calendarIdentifier: String
    public let notes: String
    public let colorComponents: [Double]

    public var color: Color {
        guard colorComponents.count >= 3 else { return ThemeTokens.indigo }
        let r = colorComponents[0]
        let g = colorComponents[1]
        let b = colorComponents[2]
        let a = colorComponents.count >= 4 ? colorComponents[3] : 1.0
        return Color(red: r, green: g, blue: b, opacity: a)
    }
}

@MainActor
@Observable
public final class EventKitManager {
    public static let shared = EventKitManager()

    private let store = EKEventStore()
    private var loadTask: Task<Void, Never>?
    public private(set) var authorizationStatus: EKAuthorizationStatus = EKEventStore.authorizationStatus(for: .event)
    public private(set) var calendars: [EKCalendar] = []
    public private(set) var eventsByDayKey: [String: [CalendarEventItem]] = [:]

    private init() {
        refreshAuthorization()
    }

    public func refreshAuthorization() {
        authorizationStatus = EKEventStore.authorizationStatus(for: .event)
        if authorizationStatus == .fullAccess {
            calendars = store.calendars(for: .event).sorted { $0.title < $1.title }
        }
    }

    public func requestAccessIfNeeded() async {
        refreshAuthorization()
        guard authorizationStatus == .notDetermined else { return }
        do {
            let granted = try await store.requestFullAccessToEvents()
            authorizationStatus = granted ? .fullAccess : .denied
            if granted {
                calendars = store.calendars(for: .event).sorted { $0.title < $1.title }
            }
        } catch {
            authorizationStatus = .denied
        }
    }

    public func loadEvents(forMonthContaining date: Date, settings: AppSettings) {
        loadTask?.cancel()

        if authorizationStatus != .fullAccess || calendars.isEmpty {
            refreshAuthorization()
        }
        guard authorizationStatus == .fullAccess, settings.overlayAppleEvents else {
            if !eventsByDayKey.isEmpty {
                eventsByDayKey = [:]
            }
            return
        }

        let cal = Calendar.gregorianCivil
        guard let monthInterval = cal.dateInterval(of: .month, for: date) else { return }
        // Expand interval slightly so leading/trailing month grid days also display event dots.
        let start = cal.date(byAdding: .day, value: -7, to: monthInterval.start) ?? monthInterval.start
        let end = cal.date(byAdding: .day, value: 7, to: monthInterval.end) ?? monthInterval.end

        let activeCalendarIDs: Set<String>?
        if settings.visibleCalendarIDs.isEmpty {
            activeCalendarIDs = nil
        } else {
            let filteredIDs = Set(
                calendars
                    .filter { settings.visibleCalendarIDs.contains($0.calendarIdentifier) }
                    .map(\.calendarIdentifier)
            )
            if filteredIDs.isEmpty {
                if !eventsByDayKey.isEmpty {
                    eventsByDayKey = [:]
                }
                return
            }
            activeCalendarIDs = filteredIDs
        }

        nonisolated(unsafe) let eventStore = store
        let includesToday = (start...end).contains(Date())

        loadTask = Task { [weak self] in
            let grouped = await Task.detached(priority: .userInitiated) {
                let targetCalendars: [EKCalendar]? = activeCalendarIDs.map { ids in
                    eventStore.calendars(for: .event).filter { ids.contains($0.calendarIdentifier) }
                }
                let predicate = eventStore.predicateForEvents(
                    withStart: start,
                    end: end,
                    calendars: targetCalendars
                )
                let ekEvents = eventStore.events(matching: predicate)

                var map: [String: [CalendarEventItem]] = [:]
                for ev in ekEvents {
                    if Task.isCancelled { return [String: [CalendarEventItem]]() }
                    let g = GregorianDate(date: ev.startDate, calendar: cal)
                    let key = Self.makeDayKey(g)
                    let comps = Self.rgbaComponents(from: ev.calendar.cgColor)
                    let item = CalendarEventItem(
                        id: ev.eventIdentifier ?? UUID().uuidString,
                        title: ev.title ?? "",
                        startDate: ev.startDate,
                        endDate: ev.endDate,
                        isAllDay: ev.isAllDay,
                        calendarTitle: ev.calendar.title,
                        calendarIdentifier: ev.calendar.calendarIdentifier,
                        notes: ev.notes ?? "",
                        colorComponents: comps
                    )
                    map[key, default: []].append(item)
                }

                for key in map.keys {
                    map[key]?.sort { $0.startDate < $1.startDate }
                }
                return map
            }.value

            guard !Task.isCancelled, let self else { return }

            self.eventsByDayKey = grouped

            if includesToday {
                let todayKey = Self.makeDayKey(GregorianDate(date: Date(), calendar: cal))
                let newCount = grouped[todayKey]?.count ?? 0
                if settings.cachedTodayEventCount != newCount {
                    settings.cachedTodayEventCount = newCount
                    WidgetCenter.shared.reloadAllTimelines()
                }
            }
        }
    }

    public func events(on gregorian: GregorianDate) -> [CalendarEventItem] {
        eventsByDayKey[dayKey(gregorian)] ?? []
    }

    public func events(on date: Date) -> [CalendarEventItem] {
        events(on: GregorianDate(date: date, calendar: .gregorianCivil))
    }

    public func searchEvents(matching query: String, around date: Date) -> [CalendarEventItem] {
        guard authorizationStatus == .fullAccess else { return [] }
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !trimmed.isEmpty else { return [] }

        let cal = Calendar.gregorianCivil
        let start = cal.date(byAdding: .year, value: -1, to: date) ?? date
        let end = cal.date(byAdding: .year, value: 1, to: date) ?? date
        let predicate = store.predicateForEvents(withStart: start, end: end, calendars: nil)
        return store.events(matching: predicate)
            .filter {
                ($0.title ?? "").lowercased().contains(trimmed) ||
                ($0.notes ?? "").lowercased().contains(trimmed)
            }
            .prefix(20)
            .map { ev in
                CalendarEventItem(
                    id: ev.eventIdentifier ?? UUID().uuidString,
                    title: ev.title ?? "",
                    startDate: ev.startDate,
                    endDate: ev.endDate,
                    isAllDay: ev.isAllDay,
                    calendarTitle: ev.calendar.title,
                    calendarIdentifier: ev.calendar.calendarIdentifier,
                    notes: ev.notes ?? "",
                    colorComponents: Self.rgbaComponents(from: ev.calendar.cgColor)
                )
            }
    }

    public func addEvent(
        title: String,
        startDate: Date,
        endDate: Date,
        isAllDay: Bool = false,
        calendarIdentifier: String?,
        notes: String = ""
    ) throws {
        let event = EKEvent(eventStore: store)
        event.title = title
        event.startDate = startDate
        event.endDate = endDate
        event.isAllDay = isAllDay
        event.notes = notes.isEmpty ? nil : notes
        if let id = calendarIdentifier, let cal = calendars.first(where: { $0.calendarIdentifier == id }) {
            event.calendar = cal
        } else {
            event.calendar = store.defaultCalendarForNewEvents
        }
        try store.save(event, span: .thisEvent)
        WidgetCenter.shared.reloadAllTimelines()
    }

    public func updateEvent(
        id: String,
        title: String,
        startDate: Date,
        endDate: Date,
        isAllDay: Bool,
        calendarIdentifier: String?,
        notes: String
    ) throws {
        guard let event = store.event(withIdentifier: id) else { return }
        event.title = title
        event.startDate = startDate
        event.endDate = endDate
        event.isAllDay = isAllDay
        event.notes = notes.isEmpty ? nil : notes
        if let calID = calendarIdentifier, let cal = calendars.first(where: { $0.calendarIdentifier == calID }) {
            event.calendar = cal
        }
        try store.save(event, span: .thisEvent)
        WidgetCenter.shared.reloadAllTimelines()
    }

    public func deleteEvent(id: String) throws {
        guard let event = store.event(withIdentifier: id) else { return }
        try store.remove(event, span: .thisEvent)
        WidgetCenter.shared.reloadAllTimelines()
    }

    private nonisolated static func rgbaComponents(from cgColor: CGColor?) -> [Double] {
        guard let cgColor,
              let converted = cgColor.converted(to: CGColorSpaceCreateDeviceRGB(), intent: .defaultIntent, options: nil),
              let components = converted.components else {
            return [0.23, 0.31, 0.65, 1.0]
        }
        if components.count >= 4 {
            return [Double(components[0]), Double(components[1]), Double(components[2]), Double(components[3])]
        } else if components.count >= 3 {
            return [Double(components[0]), Double(components[1]), Double(components[2]), 1.0]
        }
        return [0.23, 0.31, 0.65, 1.0]
    }

    private nonisolated static func makeDayKey(_ g: GregorianDate) -> String {
        "\(g.year)-\(g.month)-\(g.day)"
    }

    private func dayKey(_ g: GregorianDate) -> String {
        Self.makeDayKey(g)
    }
}
#endif
