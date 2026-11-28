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
            let nextEve = Almanac.upcomingSabbathAndHolidays(from: mm.gregorian, limit: 1).first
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
        default:
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    MoonPhaseView(phase: mm.moonPhase, size: 22)
                    Spacer()
                    Text("\(mm.gregorian.day)")
                        .font(.system(size: 20, weight: .bold).monospacedDigit())
                }
                Text(L10n.fullMyanmarDateString(mm, language: .myanmar, numerals: .myanmar))
                    .font(.custom("Noto Sans Myanmar", size: 12).weight(.semibold))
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
                }
            }
            .padding(12)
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
