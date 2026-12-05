import Foundation
import SwiftUI
import MyCalCore

#if os(macOS)
import AppKit
#elseif os(iOS)
import UIKit
#endif

public enum DateShareHelper {
    private static let isoDateFormatter: DateFormatter = {
        let df = DateFormatter()
        df.calendar = Calendar.gregorianCivil
        df.locale = Locale(identifier: "en_US_POSIX")
        df.dateFormat = "yyyy-MM-dd"
        return df
    }()

    private static let fullDateFormatter: DateFormatter = {
        let df = DateFormatter()
        df.calendar = Calendar.gregorianCivil
        df.dateStyle = .full
        return df
    }()

    public static func deepLinkURL(for date: Date) -> URL? {
        let g = GregorianDate(date: date, calendar: .gregorianCivil)
        let str = String(format: "mycal://date/%04d-%02d-%02d", g.year, g.month, g.day)
        return URL(string: str)
    }

    public static func parseDeepLink(_ url: URL) -> Date? {
        guard url.scheme?.lowercased() == "mycal" else { return nil }
        let pathParts: [String]
        if url.host?.lowercased() == "date" {
            pathParts = url.pathComponents.filter { $0 != "/" }
        } else {
            pathParts = url.pathComponents.filter { $0 != "/" }
        }
        guard let dateToken = pathParts.first else { return nil }
        return isoDateFormatter.date(from: dateToken)
    }

    public static func formattedSummary(
        for date: Date,
        language: AppLanguage,
        numerals: NumeralStyle
    ) -> String {
        let mm = CalendarEngine.myanmarDate(from: date)
        let almanac = Almanac.info(for: mm)
        let holidays = Holidays.holidays(for: mm)
        let baydin = Baydin.profile(for: mm.gregorian)

        var lines: [String] = []
        lines.append(fullDateFormatter.string(from: date))
        lines.append(L10n.fullMyanmarDateString(mm, language: language, numerals: numerals))
        lines.append(L10n.yearEraLine(mm, language: language, numerals: numerals))

        if let sabbath = almanac.sabbath.localized {
            lines.append("\(language == .myanmar ? "ဥပုသ်" : "Sabbath"): \(L10n.text(sabbath, language: language))")
        }

        if !holidays.isEmpty {
            let titles = holidays.map { L10n.text($0.title, language: language) }.joined(separator: ", ")
            lines.append("\(language == .myanmar ? "ရုံးပိတ်ရက်" : "Holidays"): \(titles)")
        }

        let maharbote = L10n.text(baydin.maharbote, language: language)
        let western = L10n.text(baydin.westernZodiac, language: language)
        let chinese = L10n.text(baydin.chineseZodiac, language: language)
        lines.append("\(language == .myanmar ? "မဟာဘုတ်" : "Maharbote"): \(maharbote) · \(western) · \(chinese)")

        if let url = deepLinkURL(for: date) {
            lines.append(url.absoluteString)
        }
        return lines.joined(separator: "\n")
    }

    @MainActor
    public static func copyToPasteboard(_ text: String) {
        #if os(macOS)
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        #elseif os(iOS)
        UIPasteboard.general.string = text
        #endif
    }
}
