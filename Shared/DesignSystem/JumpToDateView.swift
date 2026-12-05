import SwiftUI
import MyCalCore

#if !os(watchOS)
public struct CustomGregorianDatePicker: View {
    @Binding public var selection: Date
    public let language: AppLanguage

    @State private var displayedMonth: Int
    @State private var displayedYear: Int

    private static var minGregorianYear: Int { 1885 }
    private static var maxGregorianYear: Int {
        Calendar.gregorianCivil.component(.year, from: Date()) + 100
    }
    private static let shortMonths = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
    private static let weekdayLabelsEN = ["S", "M", "T", "W", "T", "F", "S"]
    private static let weekdayLabelsMY = ["နွေ", "လာ", "ဂါ", "ဟူး", "တေး", "ကြာ", "နေ"]

    public init(selection: Binding<Date>, language: AppLanguage) {
        self._selection = selection
        self.language = language
        let cal = Calendar.gregorianCivil
        _displayedMonth = State(initialValue: cal.component(.month, from: selection.wrappedValue))
        _displayedYear = State(initialValue: min(max(cal.component(.year, from: selection.wrappedValue), Self.minGregorianYear), Self.maxGregorianYear))
    }

    private var monthReferenceDate: Date {
        Calendar.gregorianCivil.date(from: DateComponents(year: displayedYear, month: displayedMonth, day: 1, hour: 12)) ?? selection
    }

    private var gridDays: [CalendarEngine.MonthGridDay] {
        CalendarEngine.monthGrid(containing: monthReferenceDate)
    }

    public var body: some View {
        let cal = Calendar.gregorianCivil
        let weekdays = language == .myanmar ? Self.weekdayLabelsMY : Self.weekdayLabelsEN

        VStack(spacing: 10) {
            HStack(spacing: 6) {
                Picker("", selection: $displayedMonth) {
                    ForEach(1...12, id: \.self) { m in
                        Text(Self.shortMonths[m - 1]).tag(m)
                    }
                }
                .labelsHidden()
                .frame(maxWidth: 96)

                Picker("", selection: $displayedYear) {
                    ForEach(Self.minGregorianYear...Self.maxGregorianYear, id: \.self) { yr in
                        Text(String(yr)).tag(yr)
                    }
                }
                .labelsHidden()
                .frame(maxWidth: 96)

                Spacer()

                Button {
                    shiftMonth(-1)
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.caption.weight(.semibold))
                }
                .buttonStyle(.bordered)
                .controlSize(.small)

                Button {
                    shiftMonth(1)
                } label: {
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 4) {
                ForEach(0..<7, id: \.self) { idx in
                    Text(weekdays[idx])
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(idx == 0 ? ThemeTokens.vermilion : .secondary)
                        .frame(maxWidth: .infinity)
                }

                ForEach(gridDays) { item in
                    let mm = CalendarEngine.myanmarDate(from: item.date)
                    let isSelected = cal.isDate(item.date, inSameDayAs: selection)
                    let isToday = cal.isDateInToday(item.date)
                    let isHoliday = !Holidays.holidays(for: mm).isEmpty
                    let isSabbath = Almanac.sabbathStatus(for: mm) == .sabbath

                    Button {
                        selection = item.date
                        if !item.isCurrentMonth {
                            displayedMonth = cal.component(.month, from: item.date)
                            displayedYear = min(max(cal.component(.year, from: item.date), Self.minGregorianYear), Self.maxGregorianYear)
                        }
                    } label: {
                        Text(String(mm.gregorian.day))
                            .font(.system(size: 12, weight: (isSelected || isToday) ? .semibold : .regular).monospacedDigit())
                            .frame(width: 28, height: 28)
                            .background(
                                Circle()
                                    .fill(isSelected ? ThemeTokens.indigo : (isSabbath && item.isCurrentMonth ? ThemeTokens.goldSoft : Color.clear))
                            )
                            .overlay(
                                Circle()
                                    .stroke(isToday && !isSelected ? ThemeTokens.indigo : Color.clear, lineWidth: 1.5)
                            )
                            .foregroundStyle(
                                isSelected ? Color.white :
                                (!item.isCurrentMonth ? Color.secondary.opacity(0.4) :
                                (isHoliday || mm.weekdayIndex == 0 ? ThemeTokens.vermilion :
                                (isSabbath ? ThemeTokens.gold : Color.primary)))
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .onChange(of: selection) { _, newValue in
            let m = cal.component(.month, from: newValue)
            let y = min(max(cal.component(.year, from: newValue), Self.minGregorianYear), Self.maxGregorianYear)
            if m != displayedMonth { displayedMonth = m }
            if y != displayedYear { displayedYear = y }
        }
    }

    private func shiftMonth(_ delta: Int) {
        let cal = Calendar.gregorianCivil
        guard let next = cal.date(byAdding: .month, value: delta, to: monthReferenceDate) else { return }
        let nextYear = cal.component(.year, from: next)
        guard (Self.minGregorianYear...Self.maxGregorianYear).contains(nextYear) else { return }
        displayedMonth = cal.component(.month, from: next)
        displayedYear = nextYear
    }
}

private enum JumpMode: Int, CaseIterable {
    case gregorian
    case myanmar
    case datePicker
}

public struct JumpToDateView: View {
    public let currentDate: Date
    public let language: AppLanguage
    public let onSelect: (Date) -> Void
    public let onDismiss: () -> Void

    @State private var mode: JumpMode = .gregorian
    @State private var gYear: Int
    @State private var mmYear: Int
    @State private var pickedDate: Date
    @State private var filterText: String = ""

    private static let shortMonths = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
    private static let fullMonths = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
    private static var minGregorianYear: Int { 1885 }
    private static var maxGregorianYear: Int {
        Calendar.gregorianCivil.component(.year, from: Date()) + 100
    }
    private static var minMyanmarYear: Int { 1247 }
    private static var maxMyanmarYear: Int {
        CalendarEngine.myanmarDate(from: Date()).year + 100
    }

    private var myanmarNumerals: NumeralStyle {
        language == .myanmar ? .myanmar : .western
    }

    public init(
        currentDate: Date,
        language: AppLanguage,
        onSelect: @escaping (Date) -> Void,
        onDismiss: @escaping () -> Void
    ) {
        self.currentDate = currentDate
        self.language = language
        self.onSelect = onSelect
        self.onDismiss = onDismiss

        let cal = Calendar.gregorianCivil
        let yr = cal.component(.year, from: currentDate)
        let mm = CalendarEngine.myanmarDate(from: currentDate)
        _gYear = State(initialValue: min(max(yr, Self.minGregorianYear), Self.maxGregorianYear))
        _mmYear = State(initialValue: min(max(mm.year, Self.minMyanmarYear), Self.maxMyanmarYear))
        _pickedDate = State(initialValue: currentDate)
    }

    public var body: some View {
        VStack(spacing: 14) {
            Picker("", selection: $mode) {
                Text(language == .myanmar ? "အင်္ဂလိပ်" : "Gregorian").tag(JumpMode.gregorian)
                Text(language == .myanmar ? "မြန်မာ" : "Myanmar").tag(JumpMode.myanmar)
                Text(language == .myanmar ? "ရက်စွဲ" : "Date").tag(JumpMode.datePicker)
            }
            .pickerStyle(.segmented)

            if mode != .datePicker {
                HStack(spacing: 6) {
                    Image(systemName: "magnifyingglass")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    TextField(
                        language == .myanmar ? "နှစ် သို့မဟုတ် လ ရိုက်ထည့်ပါ (ဥပမာ 1995, Apr)" : "Type year or month (e.g. 1995, Apr)",
                        text: $filterText
                    )
                    .textFieldStyle(.plain)
                    .font(.subheadline)
                    .onChange(of: filterText) { _, newValue in
                        applyQuickFilter(newValue)
                    }
                    if !filterText.isEmpty {
                        Button {
                            filterText = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(ThemeTokens.surface, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(ThemeTokens.border.opacity(0.6), lineWidth: 1)
                )
            }

            switch mode {
            case .gregorian:
                gregorianPanel
            case .myanmar:
                myanmarPanel
            case .datePicker:
                datePickerPanel
            }
        }
        .padding(16)
    }

    private var gregorianPanel: some View {
        let currentMonth = Calendar.gregorianCivil.component(.month, from: currentDate)
        let currentYear = Calendar.gregorianCivil.component(.year, from: currentDate)

        return VStack(spacing: 12) {
            HStack {
                Text(language == .myanmar ? "နှစ်" : "Year")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
                Spacer()
                Picker("", selection: $gYear) {
                    ForEach(Self.minGregorianYear...Self.maxGregorianYear, id: \.self) { yr in
                        Text(String(yr)).tag(yr)
                    }
                }
                .labelsHidden()
                .frame(width: 110)
            }

            quickYearSteps(year: $gYear, range: Self.minGregorianYear...Self.maxGregorianYear) {
                let now = Date()
                onSelect(now)
                onDismiss()
            }

            let trimmed = filterText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            let matchingMonths = (1...12).filter { m in
                guard !trimmed.isEmpty, Int(trimmed) == nil else { return true }
                return Self.shortMonths[m - 1].lowercased().contains(trimmed) ||
                    Self.fullMonths[m - 1].lowercased().contains(trimmed)
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                ForEach(matchingMonths.isEmpty ? Array(1...12) : matchingMonths, id: \.self) { m in
                    let isCurrent = (gYear == currentYear && m == currentMonth)
                    Button {
                        if let target = Calendar.gregorianCivil.date(from: DateComponents(year: gYear, month: m, day: 1, hour: 12)) {
                            onSelect(target)
                            onDismiss()
                        }
                    } label: {
                        Text(Self.shortMonths[m - 1])
                            .font(.subheadline.weight(isCurrent ? .semibold : .regular))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(
                                isCurrent ? ThemeTokens.indigo : ThemeTokens.indigo.opacity(0.08),
                                in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                            )
                            .foregroundStyle(isCurrent ? .white : .primary)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var myanmarPanel: some View {
        let isWatat = CalendarEngine.isWatatYear(mmYear).isWatatYear
        let monthList: [MyanmarMonthKind] = isWatat
            ? [.tagu, .kason, .nayon, .firstWaso, .secondWaso, .wagaung, .tawthalin, .thadingyut, .tazaungmon, .nadaw, .pyatho, .tabodwe, .tabaung]
            : [.tagu, .kason, .nayon, .waso, .wagaung, .tawthalin, .thadingyut, .tazaungmon, .nadaw, .pyatho, .tabodwe, .tabaung]
        let currentMM = CalendarEngine.myanmarDate(from: currentDate)

        return VStack(spacing: 12) {
            HStack {
                Text(language == .myanmar ? "မြန်မာနှစ်" : "Myanmar Year")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
                Spacer()
                Picker("", selection: $mmYear) {
                    ForEach(Self.minMyanmarYear...Self.maxMyanmarYear, id: \.self) { yr in
                        Text(L10n.formatNumber(yr, numerals: myanmarNumerals)).tag(yr)
                    }
                }
                .labelsHidden()
                .frame(width: 110)
            }

            quickYearSteps(year: $mmYear, range: Self.minMyanmarYear...Self.maxMyanmarYear) {
                let now = Date()
                onSelect(now)
                onDismiss()
            }

            let trimmed = filterText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            let filteredMonths = monthList.filter { m in
                guard !trimmed.isEmpty, Int(Numerals.toWestern(trimmed)) == nil else { return true }
                return m.localized.en.lowercased().contains(trimmed) || m.localized.my.contains(filterText.trimmingCharacters(in: .whitespacesAndNewlines))
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                ForEach(filteredMonths.isEmpty ? monthList : filteredMonths, id: \.self) { m in
                    let isCurrent = (mmYear == currentMM.year && m == currentMM.month)
                    Button {
                        let target = CalendarEngine.gregorianDate(
                            myanmarYear: mmYear,
                            month: m,
                            moonPhase: .waxing,
                            fortnightDay: 1
                        ).toDate()
                        onSelect(target)
                        onDismiss()
                    } label: {
                        Text(L10n.monthName(m, language: language))
                            .font(MyCalTypography.myanmar(size: 12, weight: isCurrent ? .semibold : .medium))
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .padding(.horizontal, 4)
                            .background(
                                isCurrent ? ThemeTokens.indigo : ThemeTokens.indigo.opacity(0.08),
                                in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                            )
                            .foregroundStyle(isCurrent ? .white : .primary)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var datePickerPanel: some View {
        VStack(spacing: 12) {
            CustomGregorianDatePicker(selection: $pickedDate, language: language)

            Button {
                onSelect(pickedDate)
                onDismiss()
            } label: {
                Text(language == .myanmar ? "သွားရန်" : "Jump to Date")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
            }
            .buttonStyle(.borderedProminent)
            .tint(ThemeTokens.indigo)
        }
    }

    private func quickYearSteps(year: Binding<Int>, range: ClosedRange<Int>, onToday: @escaping () -> Void) -> some View {
        HStack(spacing: 6) {
            stepButton("-10y") { year.wrappedValue = max(range.lowerBound, year.wrappedValue - 10) }
            stepButton("-1y") { year.wrappedValue = max(range.lowerBound, year.wrappedValue - 1) }
            Button(L10n.today(language), action: onToday)
                .font(.caption.weight(.semibold))
                .buttonStyle(.bordered)
                .controlSize(.small)
            stepButton("+1y") { year.wrappedValue = min(range.upperBound, year.wrappedValue + 1) }
            stepButton("+10y") { year.wrappedValue = min(range.upperBound, year.wrappedValue + 10) }
        }
    }

    private func stepButton(_ label: String, action: @escaping () -> Void) -> some View {
        Button(label, action: action)
            .font(.caption.monospacedDigit())
            .buttonStyle(.bordered)
            .controlSize(.small)
    }

    private func applyQuickFilter(_ text: String) {
        let western = Numerals.toWestern(text).trimmingCharacters(in: .whitespacesAndNewlines)
        if let yr = Int(western), western.count == 4 {
            if mode == .gregorian, (Self.minGregorianYear...Self.maxGregorianYear).contains(yr) {
                gYear = yr
            } else if mode == .myanmar, (Self.minMyanmarYear...Self.maxMyanmarYear).contains(yr) {
                mmYear = yr
            }
        }
    }
}
#endif
