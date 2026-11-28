import WidgetKit
import SwiftUI
import MyCalCore

struct MyCalWatchEntry: TimelineEntry {
    let date: Date
    let myanmarDate: MyanmarDate
}

struct MyCalWatchTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> MyCalWatchEntry {
        let now = Date()
        return MyCalWatchEntry(date: now, myanmarDate: CalendarEngine.myanmarDate(from: now))
    }

    func getSnapshot(in context: Context, completion: @escaping (MyCalWatchEntry) -> Void) {
        let now = Date()
        completion(MyCalWatchEntry(date: now, myanmarDate: CalendarEngine.myanmarDate(from: now)))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<MyCalWatchEntry>) -> Void) {
        let now = Date()
        let nextUpdate = Calendar.gregorianCivil.date(byAdding: .hour, value: 1, to: now) ?? now.addingTimeInterval(3600)
        completion(Timeline(entries: [MyCalWatchEntry(date: now, myanmarDate: CalendarEngine.myanmarDate(from: now))], policy: .after(nextUpdate)))
    }
}

struct MyCalWatchComplicationView: View {
    @Environment(\.widgetFamily) private var family
    let entry: MyCalWatchEntry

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
        case .accessoryCorner:
            MoonPhaseView(phase: mm.moonPhase, size: 18)
                .widgetLabel {
                    Text("\(L10n.monthName(mm.month, language: .myanmar)) \(Numerals.toMyanmar(mm.fortnightDay))")
                }
                .containerBackground(.clear, for: .widget)
        case .accessoryInline:
            Text("\(L10n.monthName(mm.month, language: .myanmar)) \(Numerals.toMyanmar(mm.fortnightDay)) · \(Numerals.toMyanmar(mm.year))")
                .containerBackground(.clear, for: .widget)
        default:
            HStack(spacing: 8) {
                MoonPhaseView(phase: mm.moonPhase, size: 22)
                VStack(alignment: .leading, spacing: 2) {
                    Text(L10n.fullMyanmarDateString(mm, language: .myanmar, numerals: .myanmar))
                        .font(MyCalTypography.myanmar(size: 12, weight: .semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    Text("BE \(Numerals.toMyanmar(mm.buddhistEraYear))")
                        .font(MyCalTypography.myanmar(size: 10, weight: .medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            .containerBackground(.clear, for: .widget)
        }
    }
}

@main
struct MyCalWatchWidgets: WidgetBundle {
    var body: some Widget {
        MyCalWatchWidget()
    }
}

struct MyCalWatchWidget: Widget {
    let kind = "MyCalWatchWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: MyCalWatchTimelineProvider()) { entry in
            MyCalWatchComplicationView(entry: entry)
        }
        .configurationDisplayName("MyCal")
        .description("Myanmar calendar watch face complications.")
        .supportedFamilies([.accessoryCircular, .accessoryCorner, .accessoryInline, .accessoryRectangular])
    }
}
