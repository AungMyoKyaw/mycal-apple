import SwiftUI
import MyCalCore

struct WatchThingyanView: View {
    @Environment(AppSettings.self) private var settings

    private var countdown: (targetYear: Int, akya: GregorianDate, newYearDay: GregorianDate, daysRemaining: Int) {
        ThingyanCalculator.nextThingyanCountdown(from: GregorianDate(date: Date()))
    }

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .stroke(ThemeTokens.vermilion.opacity(0.25), lineWidth: 6)
                    .frame(width: 74, height: 74)
                Circle()
                    .trim(from: 0, to: max(0.05, 1.0 - Double(countdown.daysRemaining) / 365.0))
                    .stroke(ThemeTokens.vermilion, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .frame(width: 74, height: 74)
                VStack(spacing: 0) {
                    Text("\(countdown.daysRemaining)")
                        .font(.system(size: 20, weight: .bold).monospacedDigit())
                    Text("DAYS")
                        .font(.system(size: 8, weight: .semibold))
                        .foregroundStyle(ThemeTokens.vermilion)
                }
            }
            Text("သင်္ကြန် \(L10n.formatNumber(countdown.targetYear, numerals: settings.numerals))")
                .font(.custom("Noto Sans Myanmar", size: 12).weight(.semibold))
                .foregroundStyle(ThemeTokens.gold)
                .myanmarSafe(lineSpacing: 2)
            Text("Akya: \(countdown.akya.month)/\(countdown.akya.day)/\(countdown.akya.year)")
                .font(.system(size: 10))
                .foregroundStyle(ThemeTokens.textSecondary)
        }
        .padding(8)
    }
}
