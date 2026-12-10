import SwiftUI
import MyCalCore

struct MacMenuBarPopoverView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(\.openWindow) private var openWindow
    @Environment(\.openSettings) private var openSettings
    @Binding var selectedDate: Date

    private var myanmarNumerals: NumeralStyle {
        settings.language == .myanmar ? .myanmar : .western
    }

    private var todayMM: MyanmarDate {
        CalendarEngine.myanmarDate(from: Date())
    }

    private var upcoming: [Almanac.UpcomingEvent] {
        Almanac.upcomingSabbathAndHolidays(from: todayMM.gregorian, limit: 2)
    }

    private var miniGridDays: [CalendarEngine.MonthGridDay] {
        CalendarEngine.monthGrid(containing: Date())
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                MoonPhaseView(phase: todayMM.moonPhase, size: 32)
                VStack(alignment: .leading, spacing: 2) {
                    Text(L10n.fullMyanmarDateString(todayMM, language: settings.language, numerals: myanmarNumerals))
                        .font(MyCalTypography.cardHeading(myanmar: true))
                        .foregroundStyle(ThemeTokens.textPrimary)
                        .myanmarSafe(lineSpacing: 2)
                    Text(L10n.yearEraLine(todayMM, language: settings.language, numerals: myanmarNumerals))
                        .font(MyCalTypography.myanmar(size: 11, weight: .medium))
                        .foregroundStyle(ThemeTokens.textSecondary)
                        .myanmarSafe(lineSpacing: 2)
                }
            }

            Divider().overlay(ThemeTokens.border)

            let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)
            let shortDays = ["S", "M", "T", "W", "T", "F", "S"]
            LazyVGrid(columns: columns, spacing: 4) {
                ForEach(0..<7, id: \.self) { idx in
                    Text(shortDays[idx])
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(idx == 0 ? ThemeTokens.vermilion : ThemeTokens.textTertiary)
                }
                ForEach(miniGridDays) { item in
                    let mm = CalendarEngine.myanmarDate(from: item.date)
                    let cal = Calendar.gregorianCivil
                    let isToday = cal.isDateInToday(item.date)
                    let isSabbath = Almanac.sabbathStatus(for: mm) == .sabbath
                    let isHoliday = !Holidays.holidays(for: mm).isEmpty

                    Text("\(mm.gregorian.day)")
                        .font(.system(size: 11.5, weight: isToday ? .bold : .medium).monospacedDigit())
                        .foregroundStyle(
                            isToday ? ThemeTokens.accentInkForeground :
                            (isHoliday ? ThemeTokens.vermilion :
                            (isSabbath ? ThemeTokens.gold : ThemeTokens.textPrimary))
                        )
                        .frame(width: 28, height: 26)
                        .background(
                            isToday ? ThemeTokens.accentInk :
                            (isSabbath ? ThemeTokens.goldSoft : Color.clear),
                            in: RoundedRectangle(cornerRadius: 7, style: .continuous)
                        )
                        .opacity(item.isCurrentMonth ? 1.0 : 0.3)
                        .onTapGesture {
                            selectedDate = item.date
                            DispatchQueue.main.async {
                                NSApp.activate()
                                openWindow(id: "main")
                            }
                        }
                }
            }

            VStack(spacing: 6) {
                ForEach(upcoming) { item in
                    let isEve = item.kind == .sabbathEve
                    HStack {
                        Text("\(item.date.month)/\(item.date.day) · \(L10n.text(item.title, language: settings.language))")
                            .font(.custom("Noto Sans Myanmar", size: 11.5).weight(.semibold))
                            .foregroundStyle(isEve ? ThemeTokens.sabbathEve : ThemeTokens.gold)
                            .myanmarSafe(lineSpacing: 1)
                        Spacer()
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(isEve ? ThemeTokens.sabbathEveSoft : ThemeTokens.goldSoft, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                }
            }

            Divider().overlay(ThemeTokens.border)

            HStack {
                Button {
                    DispatchQueue.main.async {
                        NSApp.activate()
                        openWindow(id: "main")
                    }
                } label: {
                    Text("\(L10n.openMyCal(settings.language)) ⌘O")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(ThemeTokens.textPrimary)
                }
                .buttonStyle(.plain)
                .keyboardShortcut("o", modifiers: .command)

                Spacer()

                Button {
                    DispatchQueue.main.async {
                        NSApp.activate()
                        openSettings()
                    }
                } label: {
                    Text("\(L10n.settingsTab(settings.language)) ⌘,")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(ThemeTokens.textSecondary)
                }
                .buttonStyle(.plain)
                .keyboardShortcut(",", modifiers: .command)
            }
        }
        .padding(16)
        .frame(width: 340)
        .background(ThemeTokens.surface)
    }
}
