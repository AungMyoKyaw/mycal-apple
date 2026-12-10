import SwiftUI
import MyCalCore

struct MacDayInspectorView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(EventKitManager.self) private var eventKit
    let selectedDate: Date

    @State private var showQuickAdd = false
    @State private var editingAppleEvent: CalendarEventItem?
    @State private var copiedFeedback = false

    private static let fullGregorianFormatter: DateFormatter = {
        let fmt = DateFormatter()
        fmt.dateFormat = "EEEE, MMM d, yyyy"
        return fmt
    }()

    private var myanmarNumerals: NumeralStyle {
        settings.language == .myanmar ? .myanmar : .western
    }

    private var mm: MyanmarDate {
        CalendarEngine.myanmarDate(from: selectedDate)
    }

    private var almanac: AlmanacInfo {
        Almanac.info(for: mm)
    }

    private var holidays: [MyanmarHoliday] {
        Holidays.holidays(for: mm)
    }

    private var baydin: BaydinProfile {
        Baydin.profile(for: mm.gregorian)
    }

    private var appleEvents: [CalendarEventItem] {
        settings.overlayAppleEvents ? eventKit.events(on: mm.gregorian) : []
    }

    private var upcoming: [Almanac.UpcomingEvent] {
        Almanac.upcomingSabbathAndHolidays(from: mm.gregorian, limit: 3)
    }

    private var countdown: (targetYear: Int, akya: GregorianDate, newYearDay: GregorianDate, daysRemaining: Int) {
        ThingyanCalculator.nextThingyanCountdown(from: mm.gregorian)
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    heroSection
                    Divider().overlay(ThemeTokens.border)

                    if !holidays.isEmpty {
                        holidaysSection
                        Divider().overlay(ThemeTokens.border)
                    }

                    almanacBaydinSection
                    Divider().overlay(ThemeTokens.border)

                    upcomingSection

                    if settings.overlayAppleEvents {
                        Divider().overlay(ThemeTokens.border)
                        appleEventsSection
                    }
                }
            }

            Divider().overlay(ThemeTokens.border)
            thingyanFooter
        }
        .background(ThemeTokens.canvas)
        .sheet(isPresented: $showQuickAdd) {
            MacQuickAddSheet(initialDate: selectedDate)
                .environment(settings)
                .environment(eventKit)
        }
        .sheet(item: $editingAppleEvent) { ev in
            MacQuickAddSheet(initialDate: ev.startDate, editingEvent: ev)
                .environment(settings)
                .environment(eventKit)
        }
    }

    private var heroSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                MoonPhaseView(phase: mm.moonPhase, size: 40)
                    .padding(.top, 2)

                VStack(alignment: .leading, spacing: 2) {
                    Text(Self.fullGregorianFormatter.string(from: selectedDate))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(ThemeTokens.textSecondary)

                    Text(L10n.fullMyanmarDateString(mm, language: settings.language, numerals: myanmarNumerals))
                        .font(.custom("Noto Sans Myanmar", size: 17).weight(.bold))
                        .foregroundStyle(ThemeTokens.textPrimary)
                        .myanmarSafe(lineSpacing: 3)

                    Text(L10n.yearEraLine(mm, language: settings.language, numerals: myanmarNumerals))
                        .font(MyCalTypography.myanmar(size: 11.5, weight: .regular))
                        .foregroundStyle(ThemeTokens.textSecondary)
                        .myanmarSafe(lineSpacing: 1)
                }
            }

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
            }

            HStack(spacing: 7) {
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
                    .font(.caption.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                    .background(ThemeTokens.surface, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(ThemeTokens.border, lineWidth: 1))
                }
                .buttonStyle(.plain)

                ShareLink(
                    item: DateShareHelper.formattedSummary(
                        for: selectedDate,
                        language: settings.language,
                        numerals: myanmarNumerals
                    )
                ) {
                    Label(settings.language == .myanmar ? "မျှဝေ" : "Share", systemImage: "square.and.arrow.up")
                        .font(.caption.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                        .background(ThemeTokens.surface, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(ThemeTokens.border, lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(18)
    }

    private var holidaysSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(settings.language == .myanmar ? "ရုံးပိတ်ရက်များ" : "PUBLIC HOLIDAYS")
                .font(.system(size: 10.5, weight: .bold))
                .foregroundStyle(ThemeTokens.textSecondary)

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
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(ThemeTokens.vermilionSoft, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
            }
        }
        .padding(18)
    }

    private var almanacBaydinSection: some View {
        let cols = [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)]
        return VStack(alignment: .leading, spacing: 10) {
            Text(settings.language == .myanmar ? "ပြက္ခဒိန်နှင့် ဗေဒင်" : "ALMANAC & BAYDIN")
                .font(.system(size: 10.5, weight: .bold))
                .foregroundStyle(ThemeTokens.textSecondary)

            LazyVGrid(columns: cols, spacing: 8) {
                kvBox(
                    settings.language == .myanmar ? "ရက်ကောင်း" : "Day Quality",
                    L10n.text(almanac.dayQuality, language: settings.language),
                    highlight: almanac.isYatyaza ? ThemeTokens.gold : (almanac.isPyathada ? ThemeTokens.vermilion : ThemeTokens.textPrimary)
                )
                kvBox(
                    settings.language == .myanmar ? "မဟာဘုတ်" : "Mahabote",
                    L10n.text(baydin.maharbote, language: settings.language),
                    highlight: ThemeTokens.indigo
                )
                kvBox(
                    settings.language == .myanmar ? "နဂါးလှည့်" : "Nagahle",
                    L10n.text(almanac.nagahle, language: settings.language)
                )
                kvBox(
                    settings.language == .myanmar ? "နေ့နံ" : "Weekday",
                    L10n.text(baydin.myanmarAnimal, language: settings.language)
                )
            }
        }
        .padding(18)
    }

    private func kvBox(_ label: String, _ value: String, highlight: Color = ThemeTokens.textPrimary) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label)
                .font(.system(size: 9.5, weight: .bold))
                .foregroundStyle(ThemeTokens.textSecondary)
                .textCase(.uppercase)
            Text(value)
                .font(.custom("Noto Sans Myanmar", size: 12.5).weight(.bold))
                .foregroundStyle(highlight)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .myanmarSafe(lineSpacing: 1)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ThemeTokens.surface, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(ThemeTokens.border, lineWidth: 1))
    }

    private var upcomingSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(settings.language == .myanmar ? "လာမည့် နေ့ထူးနေ့မြတ်များ" : "UPCOMING MILESTONES")
                .font(.system(size: 10.5, weight: .bold))
                .foregroundStyle(ThemeTokens.textSecondary)

            VStack(spacing: 0) {
                ForEach(Array(upcoming.enumerated()), id: \.element.id) { idx, item in
                    HStack {
                        Text(L10n.text(item.title, language: settings.language))
                            .font(.custom("Noto Sans Myanmar", size: 12.5).weight(.semibold))
                            .foregroundStyle(item.kind == .holiday ? ThemeTokens.vermilion : ThemeTokens.gold)
                            .lineLimit(1)
                        Spacer()
                        Text("\(item.date.month)/\(item.date.day)")
                            .font(.system(size: 12, weight: .semibold).monospacedDigit())
                            .foregroundStyle(ThemeTokens.textSecondary)
                    }
                    .padding(.vertical, 8)

                    if idx < upcoming.count - 1 {
                        Divider().overlay(ThemeTokens.border)
                    }
                }
            }
        }
        .padding(18)
    }

    private var appleEventsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(settings.language == .myanmar ? "APPLE CALENDAR" : "APPLE CALENDAR")
                    .font(.system(size: 10.5, weight: .bold))
                    .foregroundStyle(ThemeTokens.textSecondary)
                Spacer()
                Button {
                    showQuickAdd = true
                } label: {
                    Image(systemName: "plus.circle")
                        .font(.caption)
                }
                .buttonStyle(.plain)
                .foregroundStyle(ThemeTokens.indigo)
            }

            if appleEvents.isEmpty {
                Text(settings.language == .myanmar ? "ပွဲများ မရှိသေးပါ" : "No events on this day")
                    .font(.caption)
                    .foregroundStyle(ThemeTokens.textTertiary)
            } else {
                ForEach(appleEvents) { ev in
                    HStack(spacing: 8) {
                        Circle().fill(ev.color).frame(width: 7, height: 7)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(ev.title)
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(ThemeTokens.textPrimary)
                                .lineLimit(2)
                            Text(ev.isAllDay ? (settings.language == .myanmar ? "တစ်နေ့လုံး" : "All day") : ev.startDate.formatted(date: .omitted, time: .shortened))
                                .font(.caption2)
                                .foregroundStyle(ThemeTokens.textSecondary)
                        }
                        Spacer()
                        Button {
                            editingAppleEvent = ev
                        } label: {
                            Image(systemName: "pencil")
                                .font(.caption)
                                .foregroundStyle(ThemeTokens.textSecondary)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.vertical, 3)
                }
            }
        }
        .padding(18)
    }

    private var thingyanFooter: some View {
        let akyaDateStr = "\(countdown.akya.month)/\(countdown.akya.day)/\(String(countdown.akya.year))"
        let daysStr = L10n.formatNumber(countdown.daysRemaining, numerals: myanmarNumerals)

        return HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(settings.language == .myanmar ? "သင်္ကြန် \(L10n.formatNumber(countdown.targetYear, numerals: myanmarNumerals))" : "THINGYAN \(countdown.targetYear)")
                    .font(.system(size: 10.5, weight: .bold))
                    .foregroundStyle(ThemeTokens.vermilion)
                Text(settings.language == .myanmar ? "အကျနေ့ · \(akyaDateStr)" : "Akya Day · \(akyaDateStr)")
                    .font(MyCalTypography.myanmar(size: 11.5, weight: .regular))
                    .foregroundStyle(ThemeTokens.textSecondary)
            }
            Spacer()
            Text(settings.language == .myanmar ? "\(daysStr) ရက်" : "\(daysStr)d")
                .font(.system(size: 22, weight: .bold).monospacedDigit())
                .foregroundStyle(ThemeTokens.vermilion)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .background(ThemeTokens.vermilionSoft.opacity(0.65))
    }
}
