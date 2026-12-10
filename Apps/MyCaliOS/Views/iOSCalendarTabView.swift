import SwiftUI
import MyCalCore

struct iOSCalendarTabView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(EventKitManager.self) private var eventKit

    @Binding var displayedMonth: Date
    @Binding var selectedDate: Date

    @State private var showSettings = false
    @State private var showJumpToDate = false
    @State private var showSearch = false
    @State private var showQuickAdd = false
    @State private var editingAppleEvent: CalendarEventItem?
    @State private var showICSExport = false
    @State private var copiedFeedback = false

    private static let monthYearFormatter: DateFormatter = {
        let fmt = DateFormatter()
        fmt.dateFormat = "MMMM yyyy"
        return fmt
    }()

    private static let fullGregorianFormatter: DateFormatter = {
        let fmt = DateFormatter()
        fmt.dateFormat = "EEEE, MMM d, yyyy"
        return fmt
    }()

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)

    private var myanmarNumerals: NumeralStyle {
        settings.language == .myanmar ? .myanmar : .western
    }

    private var gridDays: [CalendarEngine.MonthGridDay] {
        CalendarEngine.monthGrid(containing: displayedMonth)
    }

    private var displayedMM: MyanmarDate {
        CalendarEngine.myanmarDate(from: displayedMonth)
    }

    private var selectedMM: MyanmarDate {
        CalendarEngine.myanmarDate(from: selectedDate)
    }

    private var nextMilestone: (item: Almanac.UpcomingEvent, daysAway: Int)? {
        let todayG = GregorianDate(date: Date())
        guard let next = Almanac.upcomingSabbathAndHolidays(from: todayG, limit: 1).first else { return nil }
        let todayJDN = JulianDate.gregorianToJulian(todayG)
        let nextJDN = JulianDate.gregorianToJulian(next.date)
        return (next, max(0, nextJDN - todayJDN))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    calendarTopBar

                    if let milestone = nextMilestone {
                        radarStrip(milestone.item, daysAway: milestone.daysAway)
                    }

                    VStack(spacing: 6) {
                        weekdayHeader
                        Divider().overlay(ThemeTokens.border)
                        monthGrid
                    }
                    .padding(.vertical, 10)
                    .padding(.horizontal, 6)
                    .background(ThemeTokens.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .stroke(ThemeTokens.border, lineWidth: 1)
                    )

                    selectedDayCard
                    almanacStrip

                    if settings.overlayAppleEvents {
                        let dayEvents = eventKit.events(on: selectedMM.gregorian)
                        if !dayEvents.isEmpty {
                            appleEventsCard(dayEvents)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 16)
            }
            .background(ThemeTokens.canvas)
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showSettings) {
                iOSSettingsTabView()
                    .environment(settings)
                    .environment(eventKit)
            }
            .sheet(isPresented: $showSearch) {
                UnifiedSearchView(referenceDate: displayedMonth) { date in
                    withAnimation(.snappy) {
                        displayedMonth = date
                        selectedDate = date
                    }
                }
                .environment(settings)
            }
            .sheet(isPresented: $showQuickAdd) {
                iOSQuickAddSheet(initialDate: selectedDate)
                    .environment(settings)
                    .environment(eventKit)
            }
            .sheet(item: $editingAppleEvent) { ev in
                iOSQuickAddSheet(initialDate: ev.startDate, editingEvent: ev)
                    .environment(settings)
                    .environment(eventKit)
            }
            .sheet(isPresented: $showICSExport) {
                ICSExportSheet()
                    .environment(settings)
            }
            .sheet(isPresented: $showJumpToDate) {
                NavigationStack {
                    ScrollView {
                        JumpToDateView(
                            currentDate: displayedMonth,
                            language: settings.language,
                            onSelect: { date in
                                withAnimation(.snappy) {
                                    displayedMonth = date
                                    selectedDate = date
                                }
                            },
                            onDismiss: { showJumpToDate = false }
                        )
                    }
                    .navigationTitle(settings.language == .myanmar ? "ရက်စွဲသို့ သွားရန်" : "Jump to Date")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button(L10n.cancel(settings.language)) {
                                showJumpToDate = false
                            }
                        }
                    }
                }
                .presentationDetents([.medium, .large])
            }
            .onAppear {
                eventKit.loadEvents(forMonthContaining: displayedMonth, settings: settings)
            }
            .onChange(of: displayedMonth) { _, newMonth in
                eventKit.loadEvents(forMonthContaining: newMonth, settings: settings)
            }
            .onChange(of: settings.overlayAppleEvents) { _, _ in
                eventKit.loadEvents(forMonthContaining: displayedMonth, settings: settings)
            }
            .onChange(of: settings.visibleCalendarIDs) { _, _ in
                eventKit.loadEvents(forMonthContaining: displayedMonth, settings: settings)
            }
        }
    }

    private var calendarTopBar: some View {
        HStack(alignment: .center, spacing: 10) {
            Button {
                showJumpToDate = true
            } label: {
                VStack(alignment: .leading, spacing: 1) {
                    HStack(spacing: 5) {
                        Text(Self.monthYearFormatter.string(from: displayedMonth))
                            .font(.system(size: 22, weight: .bold))
                            .foregroundStyle(ThemeTokens.textPrimary)
                            .lineLimit(1)
                            .fixedSize(horizontal: true, vertical: false)
                        Image(systemName: "chevron.down")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(ThemeTokens.textSecondary)
                    }
                    Text("\(L10n.monthName(displayedMM.month, language: settings.language)) \(L10n.formatNumber(displayedMM.year, numerals: myanmarNumerals))")
                        .font(.custom("Noto Sans Myanmar", size: 12).weight(.medium))
                        .foregroundStyle(ThemeTokens.textSecondary)
                        .lineLimit(1)
                        .myanmarSafe(lineSpacing: 1)
                }
            }
            .buttonStyle(.plain)

            Spacer(minLength: 8)

            HStack(spacing: 7) {
                Button {
                    withAnimation(.snappy) {
                        let now = Date()
                        displayedMonth = now
                        selectedDate = now
                    }
                } label: {
                    Text(L10n.today(settings.language))
                        .font(.system(size: 12.5, weight: .bold))
                        .foregroundStyle(ThemeTokens.textPrimary)
                        .padding(.horizontal, 12)
                        .frame(height: 34)
                        .background(ThemeTokens.surfaceSubtle, in: Capsule())
                }
                .buttonStyle(.plain)

                Button {
                    showSearch = true
                } label: {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(ThemeTokens.textPrimary)
                        .frame(width: 34, height: 34)
                        .background(ThemeTokens.surfaceSubtle, in: Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Search")

                Menu {
                    Button {
                        shiftMonth(by: -1)
                    } label: {
                        Label(settings.language == .myanmar ? "ယခင်လ" : "Previous Month", systemImage: "chevron.left")
                    }
                    Button {
                        shiftMonth(by: 1)
                    } label: {
                        Label(settings.language == .myanmar ? "နောက်လ" : "Next Month", systemImage: "chevron.right")
                    }

                    Divider()

                    Button {
                        showQuickAdd = true
                    } label: {
                        Label(L10n.addEvent(settings.language), systemImage: "calendar.badge.plus")
                    }

                    Button {
                        CalendarPrintHelper.printMonth(
                            displayedMonth: displayedMonth,
                            language: settings.language,
                            numerals: myanmarNumerals
                        )
                    } label: {
                        Label(settings.language == .myanmar ? "ပရင့်ထုတ်ရန် / PDF" : "Print Month", systemImage: "printer")
                    }

                    Button {
                        showICSExport = true
                    } label: {
                        Label(settings.language == .myanmar ? "Apple Calendar (.ics) ထုတ်ရန်" : "Export .ics Calendar…", systemImage: "square.and.arrow.up")
                    }

                    Divider()

                    Button {
                        showSettings = true
                    } label: {
                        Label(L10n.settingsTab(settings.language), systemImage: "gearshape")
                    }
                } label: {
                    Image(systemName: "gearshape")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(ThemeTokens.textPrimary)
                        .frame(width: 34, height: 34)
                        .background(ThemeTokens.surfaceSubtle, in: Circle())
                }
                .accessibilityLabel("More")
            }
        }
    }

    private func radarStrip(_ item: Almanac.UpcomingEvent, daysAway: Int) -> some View {
        let isHoliday = item.kind == .holiday
        let accent = isHoliday ? ThemeTokens.vermilion : ThemeTokens.gold
        let bg = isHoliday ? ThemeTokens.vermilionSoft : ThemeTokens.goldSoft
        let daysText = daysAway == 0
            ? L10n.today(settings.language)
            : (settings.language == .myanmar ? "\(L10n.formatNumber(daysAway, numerals: myanmarNumerals)) ရက်" : "\(daysAway)d")

        return Button {
            let target = item.date.toDate()
            withAnimation(.snappy) {
                displayedMonth = target
                selectedDate = target
            }
        } label: {
            HStack(spacing: 8) {
                Circle()
                    .fill(accent)
                    .frame(width: 8, height: 8)
                Text("\(L10n.text(item.title, language: settings.language)) · \(item.date.month)/\(item.date.day)")
                    .font(.custom("Noto Sans Myanmar", size: 12).weight(.semibold))
                    .foregroundStyle(accent)
                    .lineLimit(1)
                    .myanmarSafe(lineSpacing: 1)
                Spacer()
                Text(daysText)
                    .font(.system(size: 11, weight: .bold).monospacedDigit())
                    .foregroundStyle(accent)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(accent.opacity(0.14), in: Capsule())
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background(bg, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(accent.opacity(0.18), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private var weekdayHeader: some View {
        let labels = settings.language == .myanmar
            ? ["နွေ", "လာ", "ဂါ", "ဟူး", "တေး", "ကြာ", "နေ"]
            : ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"]
        return LazyVGrid(columns: columns, spacing: 0) {
            ForEach(0..<7, id: \.self) { idx in
                Text(labels[idx])
                    .font(.system(size: 10.5, weight: .bold))
                    .foregroundStyle(idx == 0 ? ThemeTokens.vermilion : ThemeTokens.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 4)
            }
        }
    }

    private var monthGrid: some View {
        let cal = Calendar.gregorianCivil
        return LazyVGrid(columns: columns, spacing: 4) {
            ForEach(gridDays) { item in
                let mm = CalendarEngine.myanmarDate(from: item.date)
                iOSDayCell(
                    myanmarDate: mm,
                    isSelected: cal.isDate(item.date, inSameDayAs: selectedDate),
                    isToday: cal.isDateInToday(item.date),
                    isCurrentMonth: item.isCurrentMonth,
                    appleEvents: settings.overlayAppleEvents ? eventKit.events(on: mm.gregorian) : [],
                    language: settings.language,
                    numerals: myanmarNumerals
                )
                .contentShape(Rectangle())
                .onTapGesture {
                    withAnimation(.snappy(duration: 0.2)) {
                        selectedDate = item.date
                        if !item.isCurrentMonth {
                            displayedMonth = item.date
                        }
                    }
                }
            }
        }
        .gesture(
            DragGesture(minimumDistance: 36, coordinateSpace: .local)
                .onEnded { value in
                    guard abs(value.translation.width) > abs(value.translation.height) else { return }
                    if value.translation.width < -40 {
                        shiftMonth(by: 1)
                    } else if value.translation.width > 40 {
                        shiftMonth(by: -1)
                    }
                }
        )
    }

    private var selectedDayCard: some View {
        let almanac = Almanac.info(for: selectedMM)
        let holidays = Holidays.holidays(for: selectedMM)

        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center, spacing: 12) {
                MoonPhaseView(phase: selectedMM.moonPhase, size: 38)

                VStack(alignment: .leading, spacing: 2) {
                    Text(Self.fullGregorianFormatter.string(from: selectedDate))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(ThemeTokens.textSecondary)

                    Text(L10n.fullMyanmarDateString(selectedMM, language: settings.language, numerals: myanmarNumerals))
                        .font(.custom("Noto Sans Myanmar", size: 16).weight(.bold))
                        .foregroundStyle(ThemeTokens.textPrimary)
                        .myanmarSafe(lineSpacing: 2)

                    Text(L10n.yearEraLine(selectedMM, language: settings.language, numerals: myanmarNumerals))
                        .font(MyCalTypography.myanmar(size: 11.5, weight: .regular))
                        .foregroundStyle(ThemeTokens.textSecondary)
                        .myanmarSafe(lineSpacing: 1)
                }

                Spacer(minLength: 4)

                if let badge = almanac.sabbath.localized {
                    Text(L10n.text(badge, language: settings.language))
                        .font(MyCalTypography.microBadge)
                        .foregroundStyle(almanac.sabbath == .sabbath ? ThemeTokens.gold : ThemeTokens.sabbathEve)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(
                            almanac.sabbath == .sabbath ? ThemeTokens.goldSoft : ThemeTokens.sabbathEveSoft,
                            in: Capsule()
                        )
                } else if almanac.isYatyaza {
                    Text(L10n.text(almanac.dayQuality, language: settings.language))
                        .font(MyCalTypography.microBadge)
                        .foregroundStyle(ThemeTokens.gold)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(ThemeTokens.goldSoft, in: Capsule())
                }
            }

            if !holidays.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(holidays) { holiday in
                        HStack(spacing: 8) {
                            RoundedRectangle(cornerRadius: 2)
                                .fill(ThemeTokens.vermilion)
                                .frame(width: 3, height: 18)
                            Text(L10n.text(holiday.title, language: settings.language))
                                .font(MyCalTypography.body(myanmar: settings.language == .myanmar))
                                .foregroundStyle(ThemeTokens.vermilion)
                                .myanmarSafe(lineSpacing: 2)
                        }
                    }
                }
                .padding(.vertical, 6)
                .padding(.horizontal, 10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(ThemeTokens.vermilionSoft, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            }

            Divider().overlay(ThemeTokens.border)

            HStack(spacing: 8) {
                Button {
                    let text = DateShareHelper.formattedSummary(
                        for: selectedDate,
                        language: settings.language,
                        numerals: myanmarNumerals
                    )
                    DateShareHelper.copyToPasteboard(text)
                    copiedFeedback = true
                    Task {
                        try? await Task.sleep(for: .seconds(1.5))
                        copiedFeedback = false
                    }
                } label: {
                    Label(
                        copiedFeedback ? (settings.language == .myanmar ? "ကူးပြီး" : "Copied") : (settings.language == .myanmar ? "ကူးယူ" : "Copy Date"),
                        systemImage: copiedFeedback ? "checkmark" : "doc.on.doc"
                    )
                    .font(.caption.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(ThemeTokens.surfaceSubtle, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .foregroundStyle(ThemeTokens.textPrimary)
                }
                .buttonStyle(.plain)

                ShareLink(
                    item: DateShareHelper.formattedSummary(
                        for: selectedDate,
                        language: settings.language,
                        numerals: myanmarNumerals
                    )
                ) {
                    Label(settings.language == .myanmar ? "မျှဝေရန်" : "Share", systemImage: "square.and.arrow.up")
                        .font(.caption.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(ThemeTokens.surfaceSubtle, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .foregroundStyle(ThemeTokens.textPrimary)
                }
                .buttonStyle(.plain)

                Button {
                    showQuickAdd = true
                } label: {
                    Label(settings.language == .myanmar ? "ပွဲထည့်" : "Add Event", systemImage: "calendar.badge.plus")
                        .font(.caption.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(ThemeTokens.surfaceSubtle, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .foregroundStyle(ThemeTokens.textPrimary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ThemeTokens.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(ThemeTokens.border, lineWidth: 1)
        )
    }

    private var almanacStrip: some View {
        let almanac = Almanac.info(for: selectedMM)
        let baydin = Baydin.profile(for: selectedMM.gregorian)

        return HStack(spacing: 8) {
            almanacTile(
                title: settings.language == .myanmar ? "ရက်ကောင်း" : "Almanac",
                value: L10n.text(almanac.dayQuality, language: settings.language),
                color: almanac.isYatyaza ? ThemeTokens.gold : (almanac.isPyathada ? ThemeTokens.vermilion : ThemeTokens.textPrimary)
            )
            almanacTile(
                title: settings.language == .myanmar ? "မဟာဘုတ်" : "Mahabote",
                value: L10n.text(baydin.maharbote, language: settings.language),
                color: ThemeTokens.indigo
            )
            almanacTile(
                title: settings.language == .myanmar ? "နဂါးလှည့်" : "Nagahle",
                value: L10n.text(almanac.nagahle, language: settings.language),
                color: ThemeTokens.textPrimary
            )
        }
    }

    private func almanacTile(title: String, value: String, color: Color) -> some View {
        VStack(spacing: 3) {
            Text(title)
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(ThemeTokens.textSecondary)
                .textCase(.uppercase)
            Text(value)
                .font(.custom("Noto Sans Myanmar", size: 12.5).weight(.semibold))
                .foregroundStyle(color)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .myanmarSafe(lineSpacing: 1)
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 8)
        .frame(maxWidth: .infinity)
        .background(ThemeTokens.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(ThemeTokens.border, lineWidth: 1)
        )
    }

    private func appleEventsCard(_ dayEvents: [CalendarEventItem]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(settings.language == .myanmar ? "Apple Calendar ပွဲများ" : "Apple Calendar")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(ThemeTokens.textSecondary)
                    .textCase(.uppercase)
                Spacer()
                Button {
                    showQuickAdd = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundStyle(ThemeTokens.indigo)
                }
            }

            ForEach(dayEvents) { ev in
                Button {
                    editingAppleEvent = ev
                } label: {
                    HStack(spacing: 10) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(ev.color)
                            .frame(width: 3, height: 26)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(ev.title)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(ThemeTokens.textPrimary)
                            Text(ev.isAllDay ? (settings.language == .myanmar ? "တစ်နေ့လုံး" : "All day") : ev.startDate.formatted(date: .omitted, time: .shortened))
                                .font(.caption)
                                .foregroundStyle(ThemeTokens.textSecondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption2)
                            .foregroundStyle(ThemeTokens.textTertiary)
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ThemeTokens.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(ThemeTokens.border, lineWidth: 1)
        )
    }

    private func shiftMonth(by delta: Int) {
        guard let next = Calendar.gregorianCivil.date(byAdding: .month, value: delta, to: displayedMonth) else { return }
        withAnimation(.snappy(duration: 0.25)) {
            displayedMonth = next
        }
    }
}

private struct iOSDayCell: View {
    let myanmarDate: MyanmarDate
    let isSelected: Bool
    let isToday: Bool
    let isCurrentMonth: Bool
    let appleEvents: [CalendarEventItem]
    let language: AppLanguage
    let numerals: NumeralStyle

    private var holidays: [MyanmarHoliday] {
        Holidays.holidays(for: myanmarDate)
    }

    private var sabbath: SabbathStatus {
        Almanac.sabbathStatus(for: myanmarDate)
    }

    private var isFullMoon: Bool {
        myanmarDate.moonPhase == .full
    }

    private var isHolidayOrSunday: Bool {
        !holidays.isEmpty || myanmarDate.weekdayIndex == 0
    }

    private var gregorianTextColor: Color {
        if isToday { return ThemeTokens.accentInkForeground }
        if isSelected { return ThemeTokens.indigo }
        if !isCurrentMonth { return ThemeTokens.textTertiary }
        if isHolidayOrSunday { return ThemeTokens.vermilion }
        if isFullMoon { return ThemeTokens.gold }
        return ThemeTokens.textPrimary
    }

    private var lunarLabel: String {
        switch myanmarDate.moonPhase {
        case .full:
            return language == .myanmar ? "လပြည့်" : "Full"
        case .new:
            return language == .myanmar ? "လကွယ်" : "New"
        case .waxing:
            let day = L10n.formatNumber(myanmarDate.fortnightDay, numerals: numerals)
            return language == .myanmar ? "ဆန်း \(day)" : "W+\(day)"
        case .waning:
            let day = L10n.formatNumber(myanmarDate.fortnightDay, numerals: numerals)
            return language == .myanmar ? "ဆုတ် \(day)" : "W-\(day)"
        }
    }

    private var lunarLabelColor: Color {
        if !isCurrentMonth { return ThemeTokens.textTertiary }
        if !holidays.isEmpty { return ThemeTokens.vermilion }
        if sabbath == .sabbath || isFullMoon { return ThemeTokens.gold }
        return ThemeTokens.textSecondary
    }

    var body: some View {
        VStack(spacing: 3) {
            ZStack {
                if isToday {
                    Circle()
                        .fill(ThemeTokens.accentInk)
                } else if isSelected {
                    Circle()
                        .fill(ThemeTokens.indigoSoft)
                } else if isFullMoon && isCurrentMonth {
                    Circle()
                        .fill(ThemeTokens.goldSoft)
                        .overlay(Circle().stroke(ThemeTokens.gold.opacity(0.35), lineWidth: 1))
                }

                Text(String(myanmarDate.gregorian.day))
                    .font(.system(size: 15, weight: (isSelected || isToday || isFullMoon) ? .bold : .medium).monospacedDigit())
                    .foregroundStyle(gregorianTextColor)
            }
            .frame(width: 30, height: 30)

            Text(lunarLabel)
                .font(.custom("Noto Sans Myanmar", size: 9.5).weight((sabbath == .sabbath || !holidays.isEmpty) ? .semibold : .medium))
                .foregroundStyle(lunarLabelColor)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .myanmarSafe(lineSpacing: 1)

            HStack(spacing: 3) {
                if !holidays.isEmpty {
                    Circle().fill(ThemeTokens.vermilion).frame(width: 4, height: 4)
                }
                if sabbath == .sabbath {
                    Circle().fill(ThemeTokens.gold).frame(width: 4, height: 4)
                }
                ForEach(appleEvents.prefix(2)) { ev in
                    Circle().fill(ev.color).frame(width: 4, height: 4)
                }
            }
            .frame(height: 5)
        }
        .padding(.vertical, 5)
        .frame(maxWidth: .infinity)
        .opacity(isCurrentMonth ? 1.0 : 0.35)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    private var accessibilityText: String {
        var parts = [
            "\(myanmarDate.gregorian.month)/\(myanmarDate.gregorian.day)/\(myanmarDate.gregorian.year)",
            L10n.fullMyanmarDateString(myanmarDate, language: language, numerals: numerals)
        ]
        if let sabbathLabel = sabbath.localized {
            parts.append(L10n.text(sabbathLabel, language: language))
        }
        if let holiday = holidays.first {
            parts.append(L10n.text(holiday.title, language: language))
        }
        return parts.joined(separator: ", ")
    }
}
