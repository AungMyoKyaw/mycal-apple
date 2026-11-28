import SwiftUI
import MyCalCore

struct MacMonthView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(EventKitManager.self) private var eventKit
    @Binding var displayedMonth: Date
    @Binding var selectedDate: Date

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 7)

    private var gridDays: [CalendarEngine.MonthGridDay] {
        CalendarEngine.monthGrid(containing: displayedMonth)
    }

    var body: some View {
        VStack(spacing: 10) {
            weekdayHeader
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(gridDays) { item in
                    let mm = CalendarEngine.myanmarDate(from: item.date)
                    let cal = Calendar.gregorianCivil
                    let isSelected = cal.isDate(item.date, inSameDayAs: selectedDate)
                    let isToday = cal.isDateInToday(item.date)
                    let eventCount = eventKit.events(on: mm.gregorian).count

                    DayCellView(
                        myanmarDate: mm,
                        isSelected: isSelected,
                        isToday: isToday,
                        isCurrentMonth: item.isCurrentMonth,
                        eventDotCount: eventCount,
                        language: settings.language,
                        numerals: settings.numerals
                    )
                    .onTapGesture {
                        selectedDate = item.date
                    }
                }
            }
            Spacer(minLength: 4)
            legendBar
        }
        .padding(16)
    }

    private var weekdayHeader: some View {
        let shortEN = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
        return LazyVGrid(columns: columns, spacing: 8) {
            ForEach(0..<7, id: \.self) { idx in
                HStack(spacing: 4) {
                    Text(shortEN[idx])
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(idx == 0 ? ThemeTokens.vermilion : ThemeTokens.textSecondary)
                    Text(CalendarEngine.weekdayNames[idx].my)
                        .font(.custom("Noto Sans Myanmar", size: 10))
                        .foregroundStyle(ThemeTokens.textTertiary)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 4)
            }
        }
    }

    private var legendBar: some View {
        HStack(spacing: 18) {
            legendDot(color: ThemeTokens.gold, label: settings.language == .myanmar ? "လပြည့် / ဥပုသ်" : "Full Moon / Sabbath")
            legendDot(color: ThemeTokens.vermilion, label: settings.language == .myanmar ? "ရုံးပိတ်ရက်" : "Public Holiday")
            legendDot(color: ThemeTokens.sabbathEve, label: settings.language == .myanmar ? "အဖိတ်နေ့" : "Sabbath Eve")
            legendDot(color: ThemeTokens.indigo, label: settings.language == .myanmar ? "Apple ပြက္ခဒိန်" : "Apple Calendar")
            Spacer()
        }
        .font(MyCalTypography.myanmar(size: 11, weight: .medium))
        .foregroundStyle(ThemeTokens.textSecondary)
    }

    private func legendDot(color: Color, label: String) -> some View {
        HStack(spacing: 6) {
            Circle().fill(color).frame(width: 7, height: 7)
            Text(label).myanmarSafe(lineSpacing: 2)
        }
    }
}
