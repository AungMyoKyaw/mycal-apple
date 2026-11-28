import SwiftUI

public enum MyCalTypography {
    public static func displayHero(myanmar: Bool = true) -> Font {
        myanmar
            ? .custom("Noto Sans Myanmar", size: 28).weight(.bold)
            : .system(size: 28, weight: .bold)
    }

    public static func screenTitle(myanmar: Bool = false) -> Font {
        myanmar
            ? .custom("Noto Sans Myanmar", size: 20).weight(.bold)
            : .system(size: 20, weight: .bold)
    }

    public static func cardHeading(myanmar: Bool = false) -> Font {
        myanmar
            ? .custom("Noto Sans Myanmar", size: 15).weight(.semibold)
            : .system(size: 15, weight: .semibold)
    }

    public static func body(myanmar: Bool = true) -> Font {
        myanmar
            ? .custom("Noto Sans Myanmar", size: 13).weight(.medium)
            : .system(size: 13, weight: .medium)
    }

    public static let cellGregorian: Font = .system(size: 14, weight: .semibold).monospacedDigit()

    public static let cellMyanmar: Font = .custom("Noto Sans Myanmar", size: 10).weight(.medium)

    public static let microBadge: Font = .custom("Noto Sans Myanmar", size: 10).weight(.semibold)

    public static func myanmar(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .custom("Noto Sans Myanmar", size: size).weight(weight)
    }
}

public struct MyanmarTextModifier: ViewModifier {
    let lineSpacing: CGFloat

    public func body(content: Content) -> some View {
        content
            .lineSpacing(lineSpacing)
            .padding(.vertical, 1)
            .fixedSize(horizontal: false, vertical: true)
    }
}

public extension View {
    /// Ensures >= 1.45x effective line-height and zero vertical clipping for stacked Myanmar consonants.
    func myanmarSafe(lineSpacing: CGFloat = 6) -> some View {
        modifier(MyanmarTextModifier(lineSpacing: lineSpacing))
    }
}
