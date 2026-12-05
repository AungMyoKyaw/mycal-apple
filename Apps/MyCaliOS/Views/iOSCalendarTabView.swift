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
    @State private var showLunarEditor = false
    @State private var editingLunarEvent: LunarEvent?
    @State private var showICSExport = false
    @State private var copiedFeedback = false

    private let lunarStore = LunarEventStore.shared

    private static let monthYearFormatter: DateFormatter = {
        let fmt = DateFormatter()
        fmt.dateFormat = "MMMM yyyy"
        return fmt
    }()

    private static let fullGregorianFormatter: DateFormatter = {
        let fmt = DateFormatter()
        fmt.dateFormat = "EEEE, MMMM d, yyyy"
        return fmt
    }()

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)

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

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    VStack(spacing: 8) {
                        weekdayHeader
                        monthGrid
                    }
                    .padding(.vertical, 12)
                    .padding(.horizontal, 8)
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                    selectedDayDetailCard
                    appleEventsCard
                    lunarEventsCard
                    baydinCard
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .background(Color(.systemGroupedBackground))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .topBarLeading) {
                    Button(L10n.today(settings.language)) {
                        withAnimation(.snappy) {
                            let now = Date()
                            displayedMonth = now
                            selectedDate = now
                        }
                    }
                    .fontWeight(.medium)

                    Button {
                        showSearch = true
                    } label: {
                        Image(systemName: "magnifyingglass")
                    }
                    .accessibilityLabel("Search")
                }

                ToolbarItem(placement: .principal) {
                    Button {
                        showJumpToDate = true
                    } label: {
                        VStack(spacing: 1) {
                            HStack(spacing: 4) {
                                Text(Self.monthYearFormatter.string(from: displayedMonth))
                                    .font(.headline)
                                    .foregroundStyle(.primary)
                                Image(systemName: "chevron.down")
                                    .font(.caption2.weight(.semibold))
                                    .foregroundStyle(.secondary)
                            }
                            Text("\(L10n.monthName(displayedMM.month, language: settings.language)) \(L10n.formatNumber(displayedMM.year, numerals: myanmarNumerals))")
                                .font(.custom("Noto Sans Myanmar", size: 11).weight(.medium))
                                .foregroundStyle(.secondary)
                        }
                    }
                    .buttonStyle(.plain)
                }

                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button {
                        shiftMonth(by: -1)
                    } label: {
                        Image(systemName: "chevron.left")
                    }
                    .accessibilityLabel("Previous Month")

                    Button {
                        shiftMonth(by: 1)
                    } label: {
                        Image(systemName: "chevron.right")
                    }
                    .accessibilityLabel("Next Month")

                    Menu {
                        Button {
                            showQuickAdd = true
                        } label: {
                            Label(L10n.addEvent(settings.language), systemImage: "calendar.badge.plus")
                        }

                        Button {
                            showLunarEditor = true
                        } label: {
                            Label(settings.language == .myanmar ? "မြန်မာရက်ပွဲ ထည့်ရန်" : "New Personal Lunar Event", systemImage: "sparkles")
                        }

                        Divider()

                        Button {
                            let text = DateShareHelper.formattedSummary(
                                for: selectedDate,
                                language: settings.language,
                                numerals: myanmarNumerals
                            )
                            DateShareHelper.copyToPasteboard(text)
                        } label: {
                            Label(settings.language == .myanmar ? "ရက်စွဲအချက်အလက် ကူးယူရန်" : "Copy Date Info", systemImage: "doc.on.doc")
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
                        Image(systemName: "ellipsis.circle")
                    }
                    .accessibilityLabel("More")
                }
            }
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
            .sheet(isPresented: $showLunarEditor) {
                LunarEventEditorSheet(initialDate: selectedDate)
                    .environment(settings)
            }
            .sheet(item: $editingLunarEvent) { ev in
                LunarEventEditorSheet(initialDate: selectedDate, existingEvent: ev)
                    .environment(settings)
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

    private var weekdayHeader: some View {
        let labels = settings.language == .myanmar
            ? ["နွေ", "လာ", "ဂါ", "ဟူး", "တေး", "ကြာ", "နေ"]
            : ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
        return LazyVGrid(columns: columns, spacing: 4) {
            ForEach(0..<7, id: \.self) { idx in
                Text(labels[idx])
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(idx == 0 ? ThemeTokens.vermilion : Color.secondary)
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private var monthGrid: some View {
        let cal = Calendar.gregorianCivil
        return LazyVGrid(columns: columns, spacing: 6) {
            ForEach(gridDays) { item in
                let mm = CalendarEngine.myanmarDate(from: item.date)
                iOSDayCell(
                    myanmarDate: mm,
                    isSelected: cal.isDate(item.date, inSameDayAs: selectedDate),
                    isToday: cal.isDateInToday(item.date),
                    isCurrentMonth: item.isCurrentMonth,
                    appleEvents: eventKit.events(on: mm.gregorian),
                    lunarEvents: lunarStore.events(matching: mm),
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

    private var selectedDayDetailCard: some View {
        let almanac = Almanac.info(for: selectedMM)
        let holidays = Holidays.holidays(for: selectedMM)

        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                MoonPhaseView(phase: selectedMM.moonPhase, size: 30)
                    .padding(.top, 2)

                VStack(alignment: .leading, spacing: 3) {
                    Text(L10n.fullMyanmarDateString(selectedMM, language: settings.language, numerals: myanmarNumerals))
                        .font(MyCalTypography.cardHeading(myanmar: settings.language == .myanmar))
                        .foregroundStyle(.primary)
                        .myanmarSafe(lineSpacing: 3)

                    Text(Self.fullGregorianFormatter.string(from: selectedDate))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 8)

                if let badge = almanac.sabbath.localized {
                    Text(L10n.text(badge, language: settings.language))
                        .font(MyCalTypography.microBadge)
                        .foregroundStyle(almanac.sabbath == .sabbath ? ThemeTokens.gold : ThemeTokens.sabbathEve)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(
                            almanac.sabbath == .sabbath ? ThemeTokens.goldSoft : ThemeTokens.sabbathEveSoft,
                            in: Capsule()
                        )
                }
            }

            if !holidays.isEmpty {
                Divider()
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(holidays) { holiday in
                        HStack(spacing: 10) {
                            RoundedRectangle(cornerRadius: 2)
                                .fill(ThemeTokens.vermilion)
                                .frame(width: 3, height: 20)
                            Text(L10n.text(holiday.title, language: settings.language))
                                .font(MyCalTypography.body(myanmar: settings.language == .myanmar))
                                .foregroundStyle(ThemeTokens.vermilion)
                                .myanmarSafe(lineSpacing: 2)
                        }
                    }
                }
            }

            Divider()

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Label {
                        Text(L10n.text(almanac.dayQuality, language: settings.language))
                            .font(MyCalTypography.body(myanmar: settings.language == .myanmar))
                            .foregroundStyle(.primary)
                    } icon: {
                        Image(systemName: almanac.isYatyaza ? "sparkles" : (almanac.isPyathada ? "exclamationmark.triangle" : "circle.dotted"))
                            .foregroundStyle(almanac.isYatyaza ? ThemeTokens.gold : (almanac.isPyathada ? ThemeTokens.vermilion : Color.secondary))
                    }
                    Spacer()
                    Text("\(settings.language == .myanmar ? "နဂါးလှည့်" : "Nagahle"): \(L10n.text(almanac.nagahle, language: settings.language))")
                        .font(MyCalTypography.myanmar(size: 12, weight: .medium))
                        .foregroundStyle(.secondary)
                }

                Text(L10n.yearEraLine(selectedMM, language: settings.language, numerals: myanmarNumerals))
                    .font(MyCalTypography.myanmar(size: 12, weight: .regular))
                    .foregroundStyle(.secondary)
                    .myanmarSafe(lineSpacing: 2)
            }

            HStack(spacing: 10) {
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
                        copiedFeedback ? (settings.language == .myanmar ? "ကူးပြီး" : "Copied") : (settings.language == .myanmar ? "ကူးယူ" : "Copy"),
                        systemImage: copiedFeedback ? "checkmark" : "doc.on.doc"
                    )
                    .font(.caption.weight(.medium))
                }
                .buttonStyle(.bordered)
                .controlSize(.small)

                ShareLink(
                    item: DateShareHelper.formattedSummary(
                        for: selectedDate,
                        language: settings.language,
                        numerals: myanmarNumerals
                    )
                ) {
                    Label(settings.language == .myanmar ? "မျှဝေရန်" : "Share", systemImage: "square.and.arrow.up")
                        .font(.caption.weight(.medium))
                }
                .buttonStyle(.bordered)
                .controlSize(.small)

                Spacer()
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var appleEventsCard: some View {
        let dayEvents = eventKit.events(on: selectedMM.gregorian)
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(settings.language == .myanmar ? "Apple Calendar ပွဲများ" : "Apple Calendar Events")
                    .font(MyCalTypography.myanmar(size: 13, weight: .semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                Button {
                    showQuickAdd = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundStyle(ThemeTokens.indigo)
                }
            }

            if dayEvents.isEmpty {
                Text(settings.language == .myanmar ? "ပွဲများ မရှိသေးပါ" : "No events")
                    .font(.subheadline)
                    .foregroundStyle(.tertiary)
            } else {
                ForEach(dayEvents) { ev in
                    Button {
                        editingAppleEvent = ev
                    } label: {
                        HStack(spacing: 10) {
                            Circle()
                                .fill(ev.color)
                                .frame(width: 8, height: 8)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(ev.title)
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(.primary)
                                Text(ev.isAllDay ? (settings.language == .myanmar ? "တစ်နေ့လုံး" : "All day") : ev.startDate.formatted(date: .omitted, time: .shortened))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption2)
                                .foregroundStyle(.tertiary)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var lunarEventsCard: some View {
        let dayLunarEvents = lunarStore.events(matching: selectedMM)
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(settings.language == .myanmar ? "ကိုယ်ပိုင် မြန်မာရက်ပွဲများ" : "Personal Lunar Events")
                    .font(MyCalTypography.myanmar(size: 13, weight: .semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                Button {
                    showLunarEditor = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundStyle(ThemeTokens.gold)
                }
            }

            if dayLunarEvents.isEmpty {
                Text(settings.language == .myanmar ? "မြန်မာရက်ပွဲ မရှိသေးပါ" : "No lunar events on this day")
                    .font(.subheadline)
                    .foregroundStyle(.tertiary)
            } else {
                ForEach(dayLunarEvents) { ev in
                    Button {
                        editingLunarEvent = ev
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "sparkle")
                                .font(.caption)
                                .foregroundStyle(ThemeTokens.gold)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(ev.title)
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(.primary)
                                if !ev.notes.isEmpty {
                                    Text(ev.notes)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption2)
                                .foregroundStyle(.tertiary)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var baydinCard: some View {
        let baydin = Baydin.profile(for: selectedMM.gregorian)
        return VStack(alignment: .leading, spacing: 8) {
            Text(settings.language == .myanmar ? "ဗေဒင် အကျဉ်းချုပ်" : "Baydin")
                .font(MyCalTypography.myanmar(size: 13, weight: .semibold))
                .foregroundStyle(.secondary)

            baydinRow(
                settings.language == .myanmar ? "မဟာဘုတ်" : "Maharbote",
                L10n.text(baydin.maharbote, language: settings.language),
                highlight: ThemeTokens.gold
            )
            Divider()
            baydinRow(
                settings.language == .myanmar ? "နေ့နံ" : "Animal",
                L10n.text(baydin.myanmarAnimal, language: settings.language)
            )
            Divider()
            baydinRow(
                settings.language == .myanmar ? "ရာသီခွင်" : "Western Zodiac",
                L10n.text(baydin.westernZodiac, language: settings.language)
            )
            Divider()
            baydinRow(
                settings.language == .myanmar ? "တရုတ်နှစ်" : "Chinese Zodiac",
                L10n.text(baydin.chineseZodiac, language: settings.language)
            )
            Divider()
            baydinRow(
                settings.language == .myanmar ? "ဂဏန်းဗေဒင်" : "Numerology",
                L10n.formatNumber(baydin.numerologyRoot, numerals: myanmarNumerals)
            )
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func baydinRow(_ label: String, _ value: String, highlight: Color = .primary) -> some View {
        HStack {
            Text(label)
                .font(MyCalTypography.myanmar(size: 13, weight: .regular))
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.custom("Noto Sans Myanmar", size: 13).weight(.medium))
                .foregroundStyle(highlight)
                .myanmarSafe(lineSpacing: 2)
        }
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
    let lunarEvents: [LunarEvent]
    let language: AppLanguage
    let numerals: NumeralStyle

    private var holidays: [MyanmarHoliday] {
        Holidays.holidays(for: myanmarDate)
    }

    private var sabbath: SabbathStatus {
        Almanac.sabbathStatus(for: myanmarDate)
    }

    private var isHolidayOrSunday: Bool {
        !holidays.isEmpty || myanmarDate.weekdayIndex == 0
    }

    private var gregorianTextColor: Color {
        if isSelected { return .white }
        if !isCurrentMonth { return Color(.tertiaryLabel) }
        if isToday { return ThemeTokens.indigo }
        if isHolidayOrSunday { return ThemeTokens.vermilion }
        return .primary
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
        if !isCurrentMonth { return Color(.tertiaryLabel) }
        if !holidays.isEmpty { return ThemeTokens.vermilion }
        if sabbath == .sabbath { return ThemeTokens.gold }
        return .secondary
    }

    var body: some View {
        VStack(spacing: 3) {
            ZStack {
                if isSelected {
                    Circle()
                        .fill(ThemeTokens.indigo)
                } else if isToday {
                    Circle()
                        .stroke(ThemeTokens.indigo, lineWidth: 1.5)
                }

                Text(String(myanmarDate.gregorian.day))
                    .font(.system(size: 15, weight: (isSelected || isToday) ? .semibold : .regular).monospacedDigit())
                    .foregroundStyle(gregorianTextColor)
            }
            .frame(width: 30, height: 30)

            Text(lunarLabel)
                .font(.custom("Noto Sans Myanmar", size: 9.5).weight(.medium))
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
                } else if sabbath == .sabbathEve {
                    Circle().fill(ThemeTokens.sabbathEve).frame(width: 4, height: 4)
                }
                if !lunarEvents.isEmpty {
                    Circle().fill(ThemeTokens.gold).frame(width: 4, height: 4)
                }
                ForEach(appleEvents.prefix(2)) { ev in
                    Circle().fill(ev.color).frame(width: 4, height: 4)
                }
            }
            .frame(height: 5)
        }
        .padding(.vertical, 4)
        .frame(maxWidth: .infinity)
        .opacity(isCurrentMonth ? 1.0 : 0.45)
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
