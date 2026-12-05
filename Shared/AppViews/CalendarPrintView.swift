import SwiftUI
import MyCalCore
#if os(macOS)
import AppKit
#elseif os(iOS)
import UIKit
#endif

public struct CalendarPrintView: View {
    public let displayedMonth: Date
    public let language: AppLanguage
    public let numerals: NumeralStyle

    private static let monthYearFormatter: DateFormatter = {
        let fmt = DateFormatter()
        fmt.dateFormat = "MMMM yyyy"
        return fmt
    }()

    public init(displayedMonth: Date, language: AppLanguage, numerals: NumeralStyle) {
        self.displayedMonth = displayedMonth
        self.language = language
        self.numerals = numerals
    }

    private var gridDays: [CalendarEngine.MonthGridDay] {
        CalendarEngine.monthGrid(containing: displayedMonth)
    }

    private var weeks: [[CalendarEngine.MonthGridDay]] {
        let days = gridDays
        return stride(from: 0, to: days.count, by: 7).map { idx in
            Array(days[idx..<min(idx + 7, days.count)])
        }
    }

    public var body: some View {
        let mmMonth = CalendarEngine.myanmarDate(from: displayedMonth)
        let shortEN = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]

        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text(Self.monthYearFormatter.string(from: displayedMonth))
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(.black)
                Spacer()
                Text("\(L10n.monthName(mmMonth.month, language: language)) · \(L10n.yearEraLine(mmMonth, language: language, numerals: numerals))")
                    .font(.custom("Noto Sans Myanmar", size: 13).weight(.semibold))
                    .foregroundStyle(Color(white: 0.25))
            }

            HStack(spacing: 0) {
                ForEach(0..<7, id: \.self) { idx in
                    Text(language == .myanmar ? CalendarEngine.weekdayNames[idx].my : shortEN[idx])
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(idx == 0 ? Color.red : Color(white: 0.35))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 6)
                }
            }

            VStack(spacing: 0) {
                ForEach(Array(weeks.enumerated()), id: \.offset) { _, week in
                    HStack(spacing: 0) {
                        ForEach(week) { item in
                            printCell(for: item)
                                .frame(maxWidth: .infinity, minHeight: 74, alignment: .topLeading)
                                .border(Color(white: 0.82), width: 0.5)
                        }
                    }
                }
            }
            .border(Color(white: 0.7), width: 1)

            HStack(spacing: 16) {
                Text("● \(language == .myanmar ? "ဥပုသ် / လပြည့်" : "Sabbath / Full Moon")")
                Text("● \(language == .myanmar ? "ရုံးပိတ်ရက်" : "Public Holiday")")
                Spacer()
                Text("MyCal")
                    .fontWeight(.semibold)
            }
            .font(.system(size: 10))
            .foregroundStyle(Color(white: 0.35))
        }
        .padding(24)
        .frame(width: 760)
        .background(Color.white)
        .environment(\.colorScheme, .light)
    }

    private func printCell(for item: CalendarEngine.MonthGridDay) -> some View {
        let mm = CalendarEngine.myanmarDate(from: item.date)
        let holidays = Holidays.holidays(for: mm)
        let sabbath = Almanac.sabbathStatus(for: mm)
        let isHolidayOrSunday = !holidays.isEmpty || mm.weekdayIndex == 0

        return VStack(alignment: .leading, spacing: 3) {
            HStack {
                Text(String(mm.gregorian.day))
                    .font(.system(size: 14, weight: .semibold).monospacedDigit())
                    .foregroundStyle(!item.isCurrentMonth ? Color(white: 0.65) : (isHolidayOrSunday ? Color.red : Color.black))
                Spacer()
                if mm.moonPhase == .full || mm.moonPhase == .new {
                    Circle()
                        .fill(mm.moonPhase == .full ? Color.orange : Color(white: 0.25))
                        .frame(width: 7, height: 7)
                }
            }

            Text(L10n.fullMyanmarDateString(mm, language: language, numerals: numerals))
                .font(.custom("Noto Sans Myanmar", size: 9))
                .foregroundStyle(!item.isCurrentMonth ? Color(white: 0.6) : Color(white: 0.25))
                .lineLimit(2)

            if let h = holidays.first {
                Text(L10n.text(h.title, language: language))
                    .font(.custom("Noto Sans Myanmar", size: 8).weight(.semibold))
                    .foregroundStyle(Color.red)
                    .lineLimit(1)
            } else if let s = sabbath.localized {
                Text(L10n.text(s, language: language))
                    .font(.custom("Noto Sans Myanmar", size: 8))
                    .foregroundStyle(Color.orange)
                    .lineLimit(1)
            }
        }
        .padding(6)
        .background(!holidays.isEmpty ? Color.red.opacity(0.06) : Color.white)
    }
}

@MainActor
public enum CalendarPrintHelper {
    public static func printMonth(
        displayedMonth: Date,
        language: AppLanguage,
        numerals: NumeralStyle
    ) {
        let view = CalendarPrintView(
            displayedMonth: displayedMonth,
            language: language,
            numerals: numerals
        )
        let renderer = ImageRenderer(content: view)
        renderer.scale = 2.0

        #if os(macOS)
        guard let nsImage = renderer.nsImage else { return }
        let imageView = NSImageView(frame: NSRect(origin: .zero, size: nsImage.size))
        imageView.image = nsImage
        let printInfo = NSPrintInfo.shared
        printInfo.orientation = .landscape
        printInfo.isHorizontallyCentered = true
        printInfo.isVerticallyCentered = true
        let op = NSPrintOperation(view: imageView, printInfo: printInfo)
        op.showsPrintPanel = true
        op.run()
        #elseif os(iOS)
        guard let uiImage = renderer.uiImage else { return }
        let printController = UIPrintInteractionController.shared
        let info = UIPrintInfo(dictionary: nil)
        info.outputType = .general
        info.jobName = "MyCal"
        info.orientation = .landscape
        printController.printInfo = info
        printController.printingItem = uiImage
        printController.present(animated: true)
        #endif
    }
}
