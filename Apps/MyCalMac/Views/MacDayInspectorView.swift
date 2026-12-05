import SwiftUI
import MyCalCore

struct MacDayInspectorView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(EventKitManager.self) private var eventKit
    let selectedDate: Date

    @State private var showQuickAdd = false
    @State private var editingAppleEvent: CalendarEventItem?
    @State private var showLunarEditor = false
    @State private var editingLunarEvent: LunarEvent?
    @State private var copiedFeedback = false

    private let lunarStore = LunarEventStore.shared

    private static let fullGregorianFormatter: DateFormatter = {
        let fmt = DateFormatter()
        fmt.dateStyle = .full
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
        eventKit.events(on: mm.gregorian)
    }

    private var lunarEvents: [LunarEvent] {
        lunarStore.events(matching: mm)
    }

    private var countdown: (targetYear: Int, akya: GregorianDate, newYearDay: GregorianDate, daysRemaining: Int) {
        ThingyanCalculator.nextThingyanCountdown(from: mm.gregorian)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                heroCard

                if !holidays.isEmpty {
                    holidaysSection
                }

                appleEventsSection
                lunarEventsSection
                almanacSection
                baydinSection
                thingyanCard
            }
            .padding(16)
        }
        .background(Color(nsColor: .windowBackgroundColor))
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
        .sheet(isPresented: $showLunarEditor) {
            LunarEventEditorSheet(initialDate: selectedDate)
                .environment(settings)
        }
        .sheet(item: $editingLunarEvent) { ev in
            LunarEventEditorSheet(initialDate: selectedDate, existingEvent: ev)
                .environment(settings)
        }
    }

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 12) {
                MoonPhaseView(phase: mm.moonPhase, size: 30)
                    .padding(.top, 2)

                VStack(alignment: .leading, spacing: 3) {
                    Text(Self.fullGregorianFormatter.string(from: selectedDate))
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Text(L10n.fullMyanmarDateString(mm, language: settings.language, numerals: myanmarNumerals))
                        .font(.custom("Noto Sans Myanmar", size: 17).weight(.semibold))
                        .foregroundStyle(.primary)
                        .myanmarSafe(lineSpacing: 3)
                }
            }

            Text(L10n.yearEraLine(mm, language: settings.language, numerals: myanmarNumerals))
                .font(MyCalTypography.myanmar(size: 12, weight: .regular))
                .foregroundStyle(.secondary)
                .myanmarSafe(lineSpacing: 2)

            HStack(spacing: 8) {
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

                Spacer()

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
                    Image(systemName: "square.and.arrow.up")
                        .font(.caption.weight(.medium))
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(Color(nsColor: .separatorColor).opacity(0.45), lineWidth: 1)
        )
    }

    private var holidaysSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(settings.language == .myanmar ? "ရုံးပိတ်ရက်များ" : "Public Holidays")
                .font(MyCalTypography.myanmar(size: 11, weight: .semibold))
                .foregroundStyle(.secondary)
                .myanmarSafe(lineSpacing: 2)

            VStack(alignment: .leading, spacing: 8) {
                ForEach(holidays) { holiday in
                    HStack(spacing: 10) {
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
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Color(nsColor: .separatorColor).opacity(0.45), lineWidth: 1)
            )
        }
    }

    private var appleEventsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(settings.language == .myanmar ? "Apple Calendar ပွဲများ" : "Apple Calendar Events")
                    .font(MyCalTypography.myanmar(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .myanmarSafe(lineSpacing: 2)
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

            VStack(alignment: .leading, spacing: 8) {
                if appleEvents.isEmpty {
                    Text(settings.language == .myanmar ? "ပွဲများ မရှိသေးပါ" : "No events")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                } else {
                    ForEach(appleEvents) { ev in
                        HStack(spacing: 8) {
                            Circle()
                                .fill(ev.color)
                                .frame(width: 7, height: 7)
                            VStack(alignment: .leading, spacing: 1) {
                                Text(ev.title)
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(.primary)
                                    .lineLimit(2)
                                Text(ev.isAllDay ? (settings.language == .myanmar ? "တစ်နေ့လုံး" : "All day") : ev.startDate.formatted(date: .omitted, time: .shortened))
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button {
                                editingAppleEvent = ev
                            } label: {
                                Image(systemName: "pencil")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Color(nsColor: .separatorColor).opacity(0.45), lineWidth: 1)
            )
        }
    }

    private var lunarEventsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(settings.language == .myanmar ? "ကိုယ်ပိုင် မြန်မာရက်ပွဲများ" : "Personal Lunar Events")
                    .font(MyCalTypography.myanmar(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .myanmarSafe(lineSpacing: 2)
                Spacer()
                Button {
                    showLunarEditor = true
                } label: {
                    Image(systemName: "plus.circle")
                        .font(.caption)
                }
                .buttonStyle(.plain)
                .foregroundStyle(ThemeTokens.gold)
            }

            VStack(alignment: .leading, spacing: 8) {
                if lunarEvents.isEmpty {
                    Text(settings.language == .myanmar ? "မြန်မာရက်ပွဲ မရှိသေးပါ" : "No lunar events on this day")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                } else {
                    ForEach(lunarEvents) { ev in
                        HStack(spacing: 8) {
                            Image(systemName: "sparkle")
                                .font(.caption)
                                .foregroundStyle(ThemeTokens.gold)
                            VStack(alignment: .leading, spacing: 1) {
                                Text(ev.title)
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(.primary)
                                if !ev.notes.isEmpty {
                                    Text(ev.notes)
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(2)
                                }
                            }
                            Spacer()
                            Button {
                                editingLunarEvent = ev
                            } label: {
                                Image(systemName: "pencil")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Color(nsColor: .separatorColor).opacity(0.45), lineWidth: 1)
            )
        }
    }

    private var almanacSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(settings.language == .myanmar ? "ပြက္ခဒိန် အချက်အလက်" : "Almanac")
                .font(MyCalTypography.myanmar(size: 11, weight: .semibold))
                .foregroundStyle(.secondary)
                .myanmarSafe(lineSpacing: 2)

            VStack(spacing: 8) {
                row(
                    settings.language == .myanmar ? "ရက်ကောင်းရက်မြတ်" : "Day Quality",
                    L10n.text(almanac.dayQuality, language: settings.language),
                    highlight: almanac.isYatyaza ? ThemeTokens.gold : (almanac.isPyathada ? ThemeTokens.vermilion : .primary)
                )
                Divider()
                row(
                    settings.language == .myanmar ? "နဂါးလှည့်" : "Nagahle",
                    L10n.text(almanac.nagahle, language: settings.language)
                )
            }
            .padding(12)
            .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Color(nsColor: .separatorColor).opacity(0.45), lineWidth: 1)
            )
        }
    }

    private var baydinSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(settings.language == .myanmar ? "ဗေဒင် အကျဉ်းချုပ်" : "Baydin")
                .font(MyCalTypography.myanmar(size: 11, weight: .semibold))
                .foregroundStyle(.secondary)
                .myanmarSafe(lineSpacing: 2)

            VStack(spacing: 8) {
                row(
                    settings.language == .myanmar ? "မဟာဘုတ်" : "Maharbote",
                    L10n.text(baydin.maharbote, language: settings.language),
                    highlight: ThemeTokens.gold
                )
                Divider()
                row(
                    settings.language == .myanmar ? "နေ့နံ" : "Animal",
                    L10n.text(baydin.myanmarAnimal, language: settings.language)
                )
                Divider()
                row(
                    settings.language == .myanmar ? "ရာသီခွင်" : "Western Zodiac",
                    L10n.text(baydin.westernZodiac, language: settings.language)
                )
                Divider()
                row(
                    settings.language == .myanmar ? "တရုတ်နှစ်" : "Chinese Zodiac",
                    L10n.text(baydin.chineseZodiac, language: settings.language)
                )
                Divider()
                row(
                    settings.language == .myanmar ? "ဂဏန်းဗေဒင်" : "Numerology",
                    L10n.formatNumber(baydin.numerologyRoot, numerals: myanmarNumerals)
                )
            }
            .padding(12)
            .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Color(nsColor: .separatorColor).opacity(0.45), lineWidth: 1)
            )
        }
    }

    private func row(_ label: String, _ value: String, highlight: Color = .primary) -> some View {
        HStack {
            Text(label)
                .font(MyCalTypography.myanmar(size: 12, weight: .regular))
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.custom("Noto Sans Myanmar", size: 12).weight(.medium))
                .foregroundStyle(highlight)
                .myanmarSafe(lineSpacing: 2)
        }
    }

    private var thingyanCard: some View {
        let akyaDateStr = "\(countdown.akya.month)/\(countdown.akya.day)/\(String(countdown.akya.year))"
        let subtitle: String = {
            let daysStr = L10n.formatNumber(countdown.daysRemaining, numerals: myanmarNumerals)
            if settings.language == .myanmar {
                return "အကျနေ့ (\(akyaDateStr)) အထိ \(daysStr) ရက်"
            } else {
                return "\(daysStr) days until Akya (\(akyaDateStr))"
            }
        }()

        return VStack(alignment: .leading, spacing: 4) {
            Text("\(settings.language == .myanmar ? "သင်္ကြန်" : "Thingyan") \(L10n.formatNumber(countdown.targetYear, numerals: myanmarNumerals))")
                .font(.custom("Noto Sans Myanmar", size: 13).weight(.semibold))
                .foregroundStyle(ThemeTokens.vermilion)
                .myanmarSafe(lineSpacing: 2)
            Text(subtitle)
                .font(MyCalTypography.myanmar(size: 12, weight: .regular))
                .foregroundStyle(.secondary)
                .myanmarSafe(lineSpacing: 2)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ThemeTokens.vermilionSoft, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(ThemeTokens.vermilion.opacity(0.35), lineWidth: 1)
        )
    }
}
