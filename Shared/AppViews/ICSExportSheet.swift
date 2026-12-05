import SwiftUI
import MyCalCore
#if os(macOS)
import AppKit
import UniformTypeIdentifiers
#endif

public struct ICSExportSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppSettings.self) private var settings

    @State private var yearSpan: Int = 2
    @State private var includeHolidays: Bool = true
    @State private var includeFullNewMoon: Bool = true
    @State private var includeSabbath: Bool = false
    @State private var includeThingyan: Bool = true
    @State private var includePersonalLunar: Bool = true
    @State private var statusMessage: String?

    public init() {}

    private var targetYears: [Int] {
        let base = Calendar.gregorianCivil.component(.year, from: Date())
        return Array(base..<(base + yearSpan))
    }

    public var body: some View {
        NavigationStack {
            Form {
                Section(settings.language == .myanmar ? "နှစ်အပိုင်းအခြား" : "Year Range") {
                    Picker(settings.language == .myanmar ? "နှစ်" : "Years", selection: $yearSpan) {
                        Text(settings.language == .myanmar ? "ယခုနှစ်" : "Current Year").tag(1)
                        Text(settings.language == .myanmar ? "ယခု + နောက်နှစ်" : "Current + Next Year").tag(2)
                        Text(settings.language == .myanmar ? "၃ နှစ်" : "3 Years").tag(3)
                    }
                    .pickerStyle(.segmented)
                }

                Section(settings.language == .myanmar ? "ထည့်သွင်းမည့် အကြောင်းအရာများ" : "Include Events") {
                    Toggle(settings.language == .myanmar ? "ရုံးပိတ်ရက်များ" : "Public Holidays", isOn: $includeHolidays)
                    Toggle(settings.language == .myanmar ? "သင်္ကြန်ရက်များ" : "Thingyan & Myanmar New Year", isOn: $includeThingyan)
                    Toggle(settings.language == .myanmar ? "လပြည့် / လကွယ်နေ့များ" : "Full Moon & New Moon", isOn: $includeFullNewMoon)
                    Toggle(settings.language == .myanmar ? "ဥပုသ်နေ့များ" : "Sabbath (Uposatha) Days", isOn: $includeSabbath)
                    Toggle(settings.language == .myanmar ? "ကိုယ်ပိုင် မြန်မာရက်ပွဲများ" : "Personal Lunar Events", isOn: $includePersonalLunar)
                }

                Section {
                    #if os(macOS)
                    HStack {
                        Button(settings.language == .myanmar ? ".ics ဖိုင်သိမ်းရန်" : "Save .ics File…") {
                            saveMacICS()
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(ThemeTokens.indigo)

                        Button(settings.language == .myanmar ? "Apple Calendar တွင်ဖွင့်ရန်" : "Open in Apple Calendar") {
                            openInAppleCalendar()
                        }
                        .buttonStyle(.bordered)
                    }
                    #elseif os(iOS)
                    if let url = writeTempICSFile() {
                        ShareLink(item: url) {
                            Label(
                                settings.language == .myanmar ? ".ics ဖိုင်ထုတ်ရန် / မျှဝေရန်" : "Export / Share .ics File",
                                systemImage: "square.and.arrow.up"
                            )
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(ThemeTokens.indigo)
                    }
                    #endif
                }

                if let statusMessage {
                    Section {
                        Text(statusMessage)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .formStyle(.grouped)
            .navigationTitle(settings.language == .myanmar ? "Apple Calendar သို့ .ics ထုတ်ရန်" : "Export .ics Calendar")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.cancel(settings.language)) {
                        dismiss()
                    }
                }
            }
        }
        #if os(macOS)
        .frame(minWidth: 440, minHeight: 380)
        #endif
    }

    private func buildICSString() -> String {
        let options = ICSExportOptions(
            years: targetYears,
            includeHolidays: includeHolidays,
            includeFullNewMoon: includeFullNewMoon,
            includeSabbath: includeSabbath,
            includeThingyan: includeThingyan,
            lunarEvents: includePersonalLunar ? LunarEventStore.shared.events : [],
            useMyanmarText: settings.language == .myanmar
        )
        return ICSExporter.generate(options: options)
    }

    private func writeTempICSFile() -> URL? {
        let content = buildICSString()
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("MyanmarCalendar.ics")
        do {
            try content.write(to: url, atomically: true, encoding: .utf8)
            return url
        } catch {
            return nil
        }
    }

    #if os(macOS)
    private func saveMacICS() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [UTType(filenameExtension: "ics") ?? .data]
        panel.nameFieldStringValue = "MyanmarCalendar.ics"
        if panel.runModal() == .OK, let url = panel.url {
            do {
                try buildICSString().write(to: url, atomically: true, encoding: .utf8)
                statusMessage = settings.language == .myanmar ? "သိမ်းဆည်းပြီးပါပြီ။" : "Saved to \(url.lastPathComponent)."
            } catch {
                statusMessage = error.localizedDescription
            }
        }
    }

    private func openInAppleCalendar() {
        guard let url = writeTempICSFile() else { return }
        NSWorkspace.shared.open(url)
        statusMessage = settings.language == .myanmar ? "Apple Calendar တွင် ဖွင့်လှစ်နေပါသည်။" : "Opened in Apple Calendar."
    }
    #endif
}
