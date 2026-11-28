import SwiftUI
import MyCalCore

struct MacYearView: View {
    @Environment(AppSettings.self) private var settings
    let displayedYear: Int
    let onSelectMonth: (Date) -> Void

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 14), count: 4)

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 14) {
                ForEach(1...12, id: \.self) { month in
                    monthCard(month: month)
                }
            }
            .padding(20)
        }
    }

    private func monthCard(month: Int) -> some View {
        let cal = Calendar.gregorianCivil
        let firstDate = cal.date(from: DateComponents(year: displayedYear, month: month, day: 1)) ?? Date()
        let fmt = DateFormatter()
        fmt.dateFormat = "MMMM"
        let mm = CalendarEngine.myanmarDate(from: firstDate)

        return Button {
            onSelectMonth(firstDate)
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(fmt.string(from: firstDate))
                        .font(MyCalTypography.cardHeading())
                        .foregroundStyle(ThemeTokens.textPrimary)
                    Spacer()
                    Text(L10n.monthName(mm.month, language: settings.language))
                        .font(.custom("Noto Sans Myanmar", size: 11))
                        .foregroundStyle(ThemeTokens.gold)
                }
                Text("ME \(L10n.formatNumber(mm.year, numerals: settings.numerals))")
                    .font(MyCalTypography.myanmar(size: 11, weight: .medium))
                    .foregroundStyle(ThemeTokens.textSecondary)
                    .myanmarSafe(lineSpacing: 2)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(ThemeTokens.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(ThemeTokens.border, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}
