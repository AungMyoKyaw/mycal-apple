import SwiftUI
import MyCalCore

enum MacTab: String, CaseIterable {
    case month, year, converter, baydin
}

struct MacMainView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(EventKitManager.self) private var eventKit
    @Binding var selectedDate: Date

    @State private var activeTab: MacTab = .month
    @State private var displayedMonth: Date = Date()
    @State private var showInspector: Bool = true
    @State private var showQuickAdd: Bool = false

    private var monthHeaderTitle: String {
        let fmt = DateFormatter()
        fmt.dateFormat = "MMMM yyyy"
        let gStr = fmt.string(from: displayedMonth)
        let mm = CalendarEngine.myanmarDate(from: displayedMonth)
        return "\(gStr) · \(L10n.monthName(mm.month, language: settings.language)) \(L10n.formatNumber(mm.year, numerals: settings.numerals))"
    }

    var body: some View {
        VStack(spacing: 0) {
            toolbar
            Divider().overlay(ThemeTokens.border)

            Group {
                switch activeTab {
                case .month:
                    HStack(spacing: 0) {
                        MacMonthView(
                            displayedMonth: $displayedMonth,
                            selectedDate: $selectedDate
                        )
                        if showInspector {
                            Divider().overlay(ThemeTokens.border)
                            MacDayInspectorView(selectedDate: selectedDate)
                                .frame(width: 340)
                        }
                    }
                case .year:
                    MacYearView(
                        displayedYear: Calendar.gregorianCivil.component(.year, from: displayedMonth),
                        onSelectMonth: { monthDate in
                            displayedMonth = monthDate
                            selectedDate = monthDate
                            activeTab = .month
                        }
                    )
                case .converter:
                    MacConverterView()
                case .baydin:
                    MacBaydinView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(ThemeTokens.canvas)
        }
        .sheet(isPresented: $showQuickAdd) {
            MacQuickAddSheet(initialDate: selectedDate)
                .environment(settings)
                .environment(eventKit)
        }
        .onChange(of: displayedMonth) { _, newValue in
            eventKit.loadEvents(forMonthContaining: newValue, settings: settings)
        }
    }

    private var toolbar: some View {
        HStack(spacing: 12) {
            Picker("", selection: $activeTab) {
                Text(L10n.monthTab(settings.language)).tag(MacTab.month)
                Text(L10n.yearTab(settings.language)).tag(MacTab.year)
                Text(L10n.converterTab(settings.language)).tag(MacTab.converter)
                Text(L10n.baydinTab(settings.language)).tag(MacTab.baydin)
            }
            .pickerStyle(.segmented)
            .frame(width: 320)

            Spacer()

            HStack(spacing: 10) {
                Button {
                    shiftMonth(-1)
                } label: {
                    Image(systemName: "chevron.left")
                }
                .buttonStyle(.borderless)

                Text(monthHeaderTitle)
                    .font(MyCalTypography.cardHeading(myanmar: true))
                    .foregroundStyle(ThemeTokens.textPrimary)
                    .myanmarSafe(lineSpacing: 3)

                Button {
                    shiftMonth(1)
                } label: {
                    Image(systemName: "chevron.right")
                }
                .buttonStyle(.borderless)
            }

            Spacer()

            Button(L10n.today(settings.language)) {
                let now = Date()
                displayedMonth = now
                selectedDate = now
            }
            .buttonStyle(.bordered)

            Button {
                settings.language = settings.language == .myanmar ? .english : .myanmar
            } label: {
                Text(settings.language.shortLabel)
                    .font(MyCalTypography.myanmar(size: 12, weight: .semibold))
                    .foregroundStyle(ThemeTokens.gold)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(ThemeTokens.goldSoft, in: Capsule())
            }
            .buttonStyle(.plain)

            Button {
                showQuickAdd = true
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 28, height: 28)
                    .background(ThemeTokens.indigo, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
            .buttonStyle(.plain)

            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    showInspector.toggle()
                }
            } label: {
                Image(systemName: "sidebar.right")
            }
            .buttonStyle(.bordered)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(ThemeTokens.surface)
    }

    private func shiftMonth(_ delta: Int) {
        let cal = Calendar.gregorianCivil
        if activeTab == .year {
            if let next = cal.date(byAdding: .year, value: delta, to: displayedMonth) {
                displayedMonth = next
            }
        } else {
            if let next = cal.date(byAdding: .month, value: delta, to: displayedMonth) {
                displayedMonth = next
            }
        }
    }
}
