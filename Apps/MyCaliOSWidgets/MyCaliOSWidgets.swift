import WidgetKit
import SwiftUI
import MyCalCore

struct MyCaliOSWidgetEntry: TimelineEntry {
    let date: Date
    let myanmarDate: MyanmarDate
}

struct MyCaliOSTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> MyCaliOSWidgetEntry {
        let now = Date()
        return MyCaliOSWidgetEntry(date: now, myanmarDate: CalendarEngine.myanmarDate(from: now))
    }

    func getSnapshot(in context: Context, completion: @escaping (MyCaliOSWidgetEntry) -> Void) {
        let now = Date()
        completion(MyCaliOSWidgetEntry(date: now, myanmarDate: CalendarEngine.myanmarDate(from: now)))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<MyCaliOSWidgetEntry>) -> Void) {
        let now = Date()
        let nextUpdate = Calendar.gregorianCivil.date(byAdding: .hour, value: 1, to: now) ?? now.addingTimeInterval(3600)
        completion(Timeline(entries: [MyCaliOSWidgetEntry(date: now, myanmarDate: CalendarEngine.myanmarDate(from: now))], policy: .after(nextUpdate)))
    }
}

struct MyCaliOSWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: MyCaliOSWidgetEntry

    var body: some View {
        let mm = entry.myanmarDate
        let almanac = Almanac.info(for: mm)
        let upcoming = Almanac.upcomingSabbathAndHolidays(from: mm.gregorian, limit: 3)

        switch family {
        case .accessoryCircular:
            ZStack {
                AccessoryWidgetBackground()
                Text(Numerals.toMyanmar(mm.fortnightDay))
                    .font(.custom("Noto Sans Myanmar", size: 16).weight(.bold))
            }
            .containerBackground(.clear, for: .widget)
        case .accessoryInline:
            Text("\(L10n.monthName(mm.month, language: .myanmar)) \(Numerals.toMyanmar(mm.fortnightDay))")
                .containerBackground(.clear, for: .widget)
        case .accessoryRectangular:
            let nextEve = upcoming.first
            VStack(alignment: .leading, spacing: 2) {
                Text(L10n.fullMyanmarDateString(mm, language: .myanmar, numerals: .myanmar))
                    .font(.custom("Noto Sans Myanmar", size: 12).weight(.semibold))
                if let nextEve {
                    Text("BE \(Numerals.toMyanmar(mm.buddhistEraYear)) · \(nextEve.title.my)")
                        .font(.custom("Noto Sans Myanmar", size: 10))
                        .foregroundStyle(.secondary)
                } else {
                    Text("BE \(Numerals.toMyanmar(mm.buddhistEraYear))")
                        .font(MyCalTypography.myanmar(size: 10, weight: .medium))
                        .foregroundStyle(.secondary)
                }
            }
            .containerBackground(.clear, for: .widget)
        case .systemMedium:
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
                        .lineLimit(2)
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
        default:
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("\(mm.gregorian.month)/\(mm.gregorian.day)")
                        .font(.system(size: 12, weight: .bold).monospacedDigit())
                        .foregroundStyle(ThemeTokens.gold)
                    Spacer()
                    MoonPhaseView(phase: mm.moonPhase, size: 24)
                }
                Spacer(minLength: 2)
                Text(L10n.fullMyanmarDateString(mm, language: .myanmar, numerals: .myanmar))
                    .font(.custom("Noto Sans Myanmar", size: 13).weight(.bold))
                    .foregroundStyle(ThemeTokens.textPrimary)
                    .myanmarSafe(lineSpacing: 2)
                Text("ME \(Numerals.toMyanmar(mm.year)) · \(almanac.dayQuality.my)")
                    .font(MyCalTypography.myanmar(size: 10, weight: .medium))
                    .foregroundStyle(ThemeTokens.textSecondary)
                    .lineLimit(1)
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
struct MyCaliOSWidgets: WidgetBundle {
    var body: some Widget {
        MyCaliOSWidget()
    }
}

struct MyCaliOSWidget: Widget {
    let kind = "MyCaliOSWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: MyCaliOSTimelineProvider()) { entry in
            MyCaliOSWidgetView(entry: entry)
        }
        .configurationDisplayName("MyCal")
        .description("Myanmar calendar date on Home & Lock Screen.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryCircular, .accessoryRectangular, .accessoryInline])
    }
}
