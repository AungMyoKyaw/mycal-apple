import WidgetKit
import SwiftUI
import MyCalCore

struct MyCalWidgetEntry: TimelineEntry {
    let date: Date
    let myanmarDate: MyanmarDate
    let cachedEventCount: Int
}

struct MyCalMacTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> MyCalWidgetEntry {
        let now = Date()
        return MyCalWidgetEntry(date: now, myanmarDate: CalendarEngine.myanmarDate(from: now), cachedEventCount: 2)
    }

    func getSnapshot(in context: Context, completion: @escaping (MyCalWidgetEntry) -> Void) {
        completion(makeEntry(for: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<MyCalWidgetEntry>) -> Void) {
        let now = Date()
        let entry = makeEntry(for: now)
        let nextUpdate = Calendar.gregorianCivil.date(byAdding: .hour, value: 1, to: now) ?? now.addingTimeInterval(3600)
        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }

    private func makeEntry(for date: Date) -> MyCalWidgetEntry {
        let count = SharedSuite.defaults.integer(forKey: "cachedTodayEventCount")
        return MyCalWidgetEntry(date: date, myanmarDate: CalendarEngine.myanmarDate(from: date), cachedEventCount: count)
    }
}

struct MyCalMacWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: MyCalWidgetEntry

    var body: some View {
        let mm = entry.myanmarDate
        let almanac = Almanac.info(for: mm)
        let upcoming = Almanac.upcomingSabbathAndHolidays(from: mm.gregorian, limit: 2)
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                MoonPhaseView(phase: mm.moonPhase, size: 22)
                Spacer()
                Text("\(mm.gregorian.day)")
                    .font(.system(size: 20, weight: .bold).monospacedDigit())
                    .foregroundStyle(ThemeTokens.textPrimary)
            }
            Text(L10n.fullMyanmarDateString(mm, language: .myanmar, numerals: .myanmar))
                .font(.custom("Noto Sans Myanmar", size: 13).weight(.semibold))
                .foregroundStyle(ThemeTokens.gold)
                .myanmarSafe(lineSpacing: 2)
            Text("ME \(Numerals.toMyanmar(mm.year)) · BE \(Numerals.toMyanmar(mm.buddhistEraYear))")
                .font(MyCalTypography.myanmar(size: 10, weight: .medium))
                .foregroundStyle(ThemeTokens.textSecondary)
                .myanmarSafe(lineSpacing: 2)

            if family == .systemLarge {
                let grid = CalendarEngine.monthGrid(containing: entry.date)
                let cols = Array(repeating: GridItem(.flexible(), spacing: 3), count: 7)
                LazyVGrid(columns: cols, spacing: 3) {
                    ForEach(grid) { day in
                        let dMM = CalendarEngine.myanmarDate(from: day.date)
                        let isToday = Calendar.gregorianCivil.isDateInToday(day.date)
                        Text("\(dMM.gregorian.day)")
                            .font(.system(size: 10, weight: isToday ? .bold : .regular).monospacedDigit())
                            .foregroundStyle(isToday ? .white : ThemeTokens.textPrimary)
                            .frame(maxWidth: .infinity, minHeight: 20)
                            .background(isToday ? ThemeTokens.indigo : Color.clear, in: RoundedRectangle(cornerRadius: 4))
                            .opacity(day.isCurrentMonth ? 1.0 : 0.35)
                    }
                }
            } else if family == .systemMedium {
                HStack(spacing: 6) {
                    ForEach(upcoming) { item in
                        let isEve = item.kind == .sabbathEve
                        Text("\(item.date.month)/\(item.date.day) · \(item.title.my)")
                            .font(.custom("Noto Sans Myanmar", size: 10).weight(.medium))
                            .foregroundStyle(isEve ? ThemeTokens.sabbathEve : ThemeTokens.gold)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .background(isEve ? ThemeTokens.sabbathEveSoft : ThemeTokens.goldSoft, in: Capsule())
                    }
                }
                Spacer(minLength: 2)
                Text("\(almanac.dayQuality.my) · \(entry.cachedEventCount) Apple Calendar events today")
                    .font(.custom("Noto Sans Myanmar", size: 10).weight(.medium))
                    .foregroundStyle(ThemeTokens.indigo)
            }
        }
        .padding(12)
        .containerBackground(ThemeTokens.surface, for: .widget)
    }
}

@main
struct MyCalMacWidgets: WidgetBundle {
    var body: some Widget {
        MyCalMacWidget()
    }
}

struct MyCalMacWidget: Widget {
    let kind = "MyCalMacWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: MyCalMacTimelineProvider()) { entry in
            MyCalMacWidgetView(entry: entry)
        }
        .configurationDisplayName("MyCal")
        .description("Myanmar calendar date and upcoming Sabbath.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
