import Foundation
import MyCalCore
#if canImport(WidgetKit)
import WidgetKit
#endif

@MainActor
@Observable
public final class LunarEventStore {
    public static let shared = LunarEventStore()

    public private(set) var events: [LunarEvent] = []

    private let fileName = "lunar_events.json"

    private init() {
        load()
    }

    private var storageURL: URL? {
        if let groupURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: SharedSuite.appGroupID) {
            return groupURL.appendingPathComponent(fileName)
        }
        if let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first {
            let dir = support.appendingPathComponent("MyCal", isDirectory: true)
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            return dir.appendingPathComponent(fileName)
        }
        return nil
    }

    public func load() {
        if let url = storageURL,
           let data = try? Data(contentsOf: url),
           let decoded = try? JSONDecoder().decode([LunarEvent].self, from: data) {
            events = decoded
            return
        }
        if let data = SharedSuite.defaults.data(forKey: "lunar_events_json"),
           let decoded = try? JSONDecoder().decode([LunarEvent].self, from: data) {
            events = decoded
        }
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(events) else { return }
        if let url = storageURL {
            try? data.write(to: url, options: .atomic)
        }
        SharedSuite.defaults.set(data, forKey: "lunar_events_json")
        #if canImport(WidgetKit)
        WidgetCenter.shared.reloadAllTimelines()
        #endif
        #if !os(watchOS)
        Task {
            await NotificationScheduler.shared.syncRollingSchedule(settings: AppSettings.shared)
        }
        #endif
    }

    public func add(_ event: LunarEvent) {
        events.append(event)
        save()
    }

    public func update(_ event: LunarEvent) {
        if let idx = events.firstIndex(where: { $0.id == event.id }) {
            events[idx] = event
            save()
        }
    }

    public func delete(id: UUID) {
        events.removeAll { $0.id == id }
        save()
    }

    public func events(matching mm: MyanmarDate) -> [LunarEvent] {
        events.filter { $0.matches(mm) }
    }
}
