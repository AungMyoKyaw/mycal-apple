import SwiftUI
import MyCalCore

struct MacYearView: View {
    @Environment(AppSettings.self) private var settings
    let displayedYear: Int
    let onSelectMonth: (Date) -> Void

    private static let monthNames = [
        "January", "February", "March", "April", "May", "June",
        "July", "August", "September", "October", "November", "December"
    ]
    private static let shortWeekdays = ["S", "M", "T", "W", "T", "F", "S"]

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 14), count: 4)

    private var myanmarNumerals: NumeralStyle {
        settings.language == .myanmar ? .myanmar : .western
    }

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 14) {
                ForEach(1...12, id: \.self) { month in
                    monthCard(month: month)
                }
            }
            .padding(20)
        }
        .background(Color(nsColor: .windowBackgroundColor))
    }

    private func monthCard(month: Int) -> some View {
        let cal = Calendar.gregorianCivil
        let firstDate = cal.date(from: DateComponents(year: displayedYear, month: month, day: 1, hour: 12)) ?? Date()
        let mm = CalendarEngine.myanmarDate(from: firstDate)
        let days = CalendarEngine.monthGrid(containing: firstDate)

        return Button {
            onSelectMonth(firstDate)
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline) {
                    Text(Self.monthNames[month - 1])
                        .font(.headline)
                        .foregroundStyle(.primary)
                    Spacer()
                    Text("\(L10n.monthName(mm.month, language: settings.language)) \(L10n.formatNumber(mm.year, numerals: myanmarNumerals))")
                        .font(.custom("Noto Sans Myanmar", size: 11).weight(.medium))
                        .foregroundStyle(ThemeTokens.gold)
                        .lineLimit(1)
                }

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 2), count: 7), spacing: 3) {
                    ForEach(0..<7, id: \.self) { idx in
                        Text(Self.shortWeekdays[idx])
                            .font(.system(size: 9, weight: .semibold))
                            .foregroundStyle(idx == 0 ? ThemeTokens.vermilion : .secondary)
                            .frame(maxWidth: .infinity)
                    }

                    ForEach(days) { item in
                        let dayMM = CalendarEngine.myanmarDate(from: item.date)
                        let isToday = cal.isDateInToday(item.date)
                        let isHoliday = !Holidays.holidays(for: dayMM).isEmpty
                        let isSabbath = Almanac.sabbathStatus(for: dayMM) == .sabbath

                        Text(item.isCurrentMonth ? String(dayMM.gregorian.day) : "")
                            .font(.system(size: 10, weight: isToday ? .bold : .regular).monospacedDigit())
                            .frame(width: 20, height: 18)
                            .background(isToday ? ThemeTokens.indigo : Color.clear, in: Circle())
                            .foregroundStyle(
                                isToday ? Color.white :
                                (isHoliday || dayMM.weekdayIndex == 0 ? ThemeTokens.vermilion :
                                (isSabbath ? ThemeTokens.gold : Color.primary))
                            )
                    }
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Color(nsColor: .separatorColor).opacity(0.45), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}
