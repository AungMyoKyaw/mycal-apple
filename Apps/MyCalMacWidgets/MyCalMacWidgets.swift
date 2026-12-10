import WidgetKit
import SwiftUI
import MyCalCore

struct MyCalWidgetEntry: TimelineEntry {
    let date: Date
    let myanmarDate: MyanmarDate
}

struct MyCalMacTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> MyCalWidgetEntry {
        let now = Date()
        return MyCalWidgetEntry(date: now, myanmarDate: CalendarEngine.myanmarDate(from: now))
    }

    func getSnapshot(in context: Context, completion: @escaping (MyCalWidgetEntry) -> Void) {
        let now = Date()
        completion(MyCalWidgetEntry(date: now, myanmarDate: CalendarEngine.myanmarDate(from: now)))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<MyCalWidgetEntry>) -> Void) {
        let now = Date()
        let nextUpdate = Calendar.gregorianCivil.date(byAdding: .hour, value: 1, to: now) ?? now.addingTimeInterval(3600)
        completion(Timeline(entries: [MyCalWidgetEntry(date: now, myanmarDate: CalendarEngine.myanmarDate(from: now))], policy: .after(nextUpdate)))
    }
}

struct MyCalMacWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: MyCalWidgetEntry

    var body: some View {
        let mm = entry.myanmarDate
        let almanac = Almanac.info(for: mm)
        let upcoming = Almanac.upcomingSabbathAndHolidays(from: mm.gregorian, limit: 3)

        if family == .systemMedium {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 5) {
                    HStack {
                        MoonPhaseView(phase: mm.moonPhase, size: 22)
                        Spacer()
                        Text("\(mm.gregorian.month)/\(mm.gregorian.day)")
                            .font(.system(size: 12, weight: .bold).monospacedDigit())
                            .foregroundStyle(ThemeTokens.gold)
                    }
                    Spacer(minLength: 2)
                    Text(L10n.fullMyanmarDateString(mm, language: .myanmar, numerals: .myanmar))
                        .font(.custom("Noto Sans Myanmar", size: 13.5).weight(.bold))
                        .foregroundStyle(ThemeTokens.textPrimary)
                        .myanmarSafe(lineSpacing: 2)
                    Text("ME \(Numerals.toMyanmar(mm.year)) · BE \(Numerals.toMyanmar(mm.buddhistEraYear))")
                        .font(MyCalTypography.myanmar(size: 10, weight: .medium))
                        .foregroundStyle(ThemeTokens.textSecondary)
                    Text(almanac.dayQuality.my)
                        .font(.custom("Noto Sans Myanmar", size: 10).weight(.semibold))
                        .foregroundStyle(ThemeTokens.gold)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(ThemeTokens.goldSoft, in: Capsule())
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Divider().overlay(ThemeTokens.border)

                VStack(alignment: .leading, spacing: 6) {
                    Text("UPCOMING")
                        .font(.system(size: 9.5, weight: .bold))
                        .foregroundStyle(ThemeTokens.textSecondary)
                    ForEach(upcoming) { item in
                        HStack(spacing: 5) {
                            Text("\(item.date.month)/\(item.date.day)")
                                .font(.system(size: 10.5, weight: .bold).monospacedDigit())
                                .foregroundStyle(item.kind == .holiday ? ThemeTokens.vermilion : ThemeTokens.gold)
                            Text(item.title.my)
                                .font(.custom("Noto Sans Myanmar", size: 10.5).weight(.medium))
                                .foregroundStyle(ThemeTokens.textPrimary)
                                .lineLimit(1)
                        }
                    }
                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(14)
            .containerBackground(ThemeTokens.surface, for: .widget)
        } else {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("\(mm.gregorian.month)/\(mm.gregorian.day)")
                        .font(.system(size: 12, weight: .bold).monospacedDigit())
                        .foregroundStyle(ThemeTokens.gold)
                    Spacer()
                    MoonPhaseView(phase: mm.moonPhase, size: 22)
                }
                Text(L10n.fullMyanmarDateString(mm, language: .myanmar, numerals: .myanmar))
                    .font(.custom("Noto Sans Myanmar", size: 13).weight(.bold))
                    .foregroundStyle(ThemeTokens.textPrimary)
                    .myanmarSafe(lineSpacing: 2)
                Text("ME \(Numerals.toMyanmar(mm.year)) · \(almanac.dayQuality.my)")
                    .font(MyCalTypography.myanmar(size: 10, weight: .medium))
                    .foregroundStyle(ThemeTokens.textSecondary)

                if family == .systemLarge {
                    let grid = CalendarEngine.monthGrid(containing: entry.date)
                    let cols = Array(repeating: GridItem(.flexible(), spacing: 3), count: 7)
                    LazyVGrid(columns: cols, spacing: 3) {
                        ForEach(grid) { day in
                            let dMM = CalendarEngine.myanmarDate(from: day.date)
                            let isToday = Calendar.gregorianCivil.isDateInToday(day.date)
                            Text("\(dMM.gregorian.day)")
                                .font(.system(size: 10, weight: isToday ? .bold : .medium).monospacedDigit())
                                .foregroundStyle(isToday ? ThemeTokens.accentInkForeground : ThemeTokens.textPrimary)
                                .frame(maxWidth: .infinity, minHeight: 20)
                                .background(isToday ? ThemeTokens.accentInk : Color.clear, in: RoundedRectangle(cornerRadius: 5))
                                .opacity(day.isCurrentMonth ? 1.0 : 0.3)
                        }
                    }
                }
            }
            .padding(14)
            .containerBackground(ThemeTokens.surface, for: .widget)
        }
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
