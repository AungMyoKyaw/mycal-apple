import SwiftUI
import MyCalCore

enum MacTab: String, CaseIterable {
    case month, year, converter
}

struct MacMainView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(EventKitManager.self) private var eventKit
    @Binding var selectedDate: Date

    @State private var activeTab: MacTab = .month
    @State private var displayedMonth: Date = Date()
    @State private var showInspector: Bool = true
    @State private var showJumpToDate: Bool = false
    @State private var showSearch: Bool = false
    @State private var showQuickAdd: Bool = false
    @State private var showICSExport: Bool = false
    @State private var showLunarEventEditor: Bool = false

    private static let monthYearFormatter: DateFormatter = {
        let fmt = DateFormatter()
        fmt.dateFormat = "MMMM yyyy"
        return fmt
    }()

    private var myanmarNumerals: NumeralStyle {
        settings.language == .myanmar ? .myanmar : .western
    }

    private var monthHeaderTitle: String {
        let gStr = Self.monthYearFormatter.string(from: displayedMonth)
        let mm = CalendarEngine.myanmarDate(from: displayedMonth)
        return "\(gStr) · \(L10n.monthName(mm.month, language: settings.language)) \(L10n.formatNumber(mm.year, numerals: myanmarNumerals))"
    }

    var body: some View {
        NavigationStack {
            Group {
                switch activeTab {
                case .month:
                    HStack(spacing: 0) {
                        MacMonthView(
                            displayedMonth: $displayedMonth,
                            selectedDate: $selectedDate
                        )
                        if showInspector {
                            Divider()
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
                    MacConverterView(onOpenInCalendar: { date in
                        displayedMonth = date
                        selectedDate = date
                        activeTab = .month
                    })
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(nsColor: .windowBackgroundColor))
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .navigation) {
                    Picker("", selection: $activeTab) {
                        Text(L10n.monthTab(settings.language)).tag(MacTab.month)
                        Text(L10n.yearTab(settings.language)).tag(MacTab.year)
                        Text(L10n.converterTab(settings.language)).tag(MacTab.converter)
                    }
                    .pickerStyle(.segmented)
                }

                ToolbarItem(placement: .principal) {
                    if activeTab == .month || activeTab == .year {
                        HStack(spacing: 8) {
                            Button {
                                shiftMonth(-1)
                            } label: {
                                Image(systemName: "chevron.left")
                            }
                            .keyboardShortcut("[", modifiers: .command)
                            .accessibilityLabel("Previous")

                            Button {
                                showJumpToDate.toggle()
                            } label: {
                                HStack(spacing: 4) {
                                    Text(monthHeaderTitle)
                                        .font(.headline)
                                        .foregroundStyle(.primary)
                                        .lineLimit(1)
                                    Image(systemName: "chevron.down")
                                        .font(.caption2.weight(.semibold))
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .buttonStyle(.plain)
                            .keyboardShortcut("g", modifiers: .command)
                            .popover(isPresented: $showJumpToDate, arrowEdge: .bottom) {
                                JumpToDateView(
                                    currentDate: displayedMonth,
                                    language: settings.language,
                                    onSelect: { date in
                                        displayedMonth = date
                                        selectedDate = date
                                    },
                                    onDismiss: { showJumpToDate = false }
                                )
                                .frame(width: 340)
                            }

                            Button {
                                shiftMonth(1)
                            } label: {
                                Image(systemName: "chevron.right")
                            }
                            .keyboardShortcut("]", modifiers: .command)
                            .accessibilityLabel("Next")
                        }
                    }
                }

                ToolbarItemGroup(placement: .primaryAction) {
                    Button {
                        showSearch = true
                    } label: {
                        Image(systemName: "magnifyingglass")
                    }
                    .keyboardShortcut("f", modifiers: .command)
                    .accessibilityLabel("Search")

                    Button {
                        showQuickAdd = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .keyboardShortcut("n", modifiers: .command)
                    .accessibilityLabel(L10n.addEvent(settings.language))

                    Button(L10n.today(settings.language)) {
                        jumpToToday()
                    }
                    .keyboardShortcut("t", modifiers: .command)

                    Menu {
                        Button {
                            showJumpToDate = true
                        } label: {
                            Label(settings.language == .myanmar ? "ရက်စွဲသို့ သွားရန်" : "Jump to Date", systemImage: "calendar.badge.clock")
                        }
                        .keyboardShortcut("j", modifiers: .command)

                        Button {
                            showLunarEventEditor = true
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
                            Label(settings.language == .myanmar ? "ရက်စွဲအချက်အလက် ကူးယူရန်" : "Copy Selected Date Info", systemImage: "doc.on.doc")
                        }

                        Button {
                            CalendarPrintHelper.printMonth(
                                displayedMonth: displayedMonth,
                                language: settings.language,
                                numerals: myanmarNumerals
                            )
                        } label: {
                            Label(settings.language == .myanmar ? "ပရင့်ထုတ်ရန် / PDF" : "Print / Save PDF…", systemImage: "printer")
                        }
                        .keyboardShortcut("p", modifiers: .command)

                        Button {
                            showICSExport = true
                        } label: {
                            Label(settings.language == .myanmar ? "Apple Calendar (.ics) ထုတ်ရန်" : "Export .ics for Apple Calendar…", systemImage: "square.and.arrow.up")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                    .accessibilityLabel("More Actions")

                    Button {
                        settings.language = settings.language == .myanmar ? .english : .myanmar
                    } label: {
                        Text(settings.language.shortLabel)
                            .font(MyCalTypography.myanmar(size: 12, weight: .semibold))
                            .foregroundStyle(ThemeTokens.gold)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(ThemeTokens.goldSoft, in: Capsule())
                    }
                    .buttonStyle(.plain)

                    if activeTab == .month {
                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                showInspector.toggle()
                            }
                        } label: {
                            Image(systemName: "sidebar.right")
                        }
                        .accessibilityLabel("Toggle Inspector")
                    }
                }
            }
            .sheet(isPresented: $showSearch) {
                UnifiedSearchView(referenceDate: displayedMonth) { date in
                    displayedMonth = date
                    selectedDate = date
                    activeTab = .month
                }
                .environment(settings)
            }
            .sheet(isPresented: $showQuickAdd) {
                MacQuickAddSheet(initialDate: selectedDate)
                    .environment(settings)
                    .environment(eventKit)
            }
            .sheet(isPresented: $showICSExport) {
                ICSExportSheet()
                    .environment(settings)
            }
            .sheet(isPresented: $showLunarEventEditor) {
                LunarEventEditorSheet(initialDate: selectedDate)
                    .environment(settings)
            }
            .onChange(of: selectedDate) { _, newDate in
                let cal = Calendar.gregorianCivil
                if !cal.isDate(newDate, equalTo: displayedMonth, toGranularity: .month) {
                    displayedMonth = newDate
                }
            }
            .task {
                await eventKit.requestAccessIfNeeded()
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

    private func jumpToToday() {
        withAnimation(.snappy) {
            let now = Date()
            displayedMonth = now
            selectedDate = now
        }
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
