import SwiftUI
import MyCalCore

struct WatchUpcomingView: View {
    @Environment(AppSettings.self) private var settings

    private var upcoming: [(date: GregorianDate, title: String, color: Color)] {
        let startJDN = JulianDate.gregorianToJulian(GregorianDate(date: Date()))
        var items: [(GregorianDate, String, Color)] = []
        for offset in 0..<45 {
            if items.count >= 3 { break }
            let mm = CalendarEngine.myanmarDate(fromJDN: startJDN + offset)
            if let holiday = Holidays.holidays(for: mm).first {
                items.append((mm.gregorian, L10n.text(holiday.title, language: settings.language), ThemeTokens.vermilion))
            } else if Almanac.sabbathStatus(for: mm) == .sabbath {
                items.append((mm.gregorian, L10n.sabbathBadge(.sabbath, language: settings.language), ThemeTokens.gold))
            }
        }
        return items
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(settings.language == .myanmar ? "လာမည့်ရက်များ" : "Upcoming")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(ThemeTokens.indigo)
            ForEach(Array(upcoming.enumerated()), id: \.offset) { _, item in
                HStack {
                    Text(item.title)
                        .font(.custom("Noto Sans Myanmar", size: 12).weight(.semibold))
                        .foregroundStyle(item.color)
                        .lineLimit(1)
                    Spacer(minLength: 4)
                    Text("\(item.date.month)/\(item.date.day)")
                        .font(.system(size: 10.5, weight: .semibold).monospacedDigit())
                        .foregroundStyle(ThemeTokens.textSecondary)
                }
                .padding(.horizontal, 9)
                .padding(.vertical, 7)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white.opacity(0.09), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
        }
        .padding(8)
    }
}
