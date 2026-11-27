import SwiftUI
import MyCalCore

public struct MoonPhaseView: View {
    public let phase: MoonPhase
    public let size: CGFloat

    public init(phase: MoonPhase, size: CGFloat = 24) {
        self.phase = phase
        self.size = size
    }

    public var body: some View {
        ZStack {
            switch phase {
            case .full:
                Circle()
                    .fill(ThemeTokens.gold.opacity(0.22))
                    .frame(width: size * 1.28, height: size * 1.28)
                Circle()
                    .fill(ThemeTokens.gold)
                    .frame(width: size, height: size)

            case .new:
                Circle()
                    .fill(ThemeTokens.surfaceElevated)
                    .frame(width: size, height: size)
                Circle()
                    .stroke(ThemeTokens.indigo, lineWidth: max(1.5, size * 0.1))
                    .frame(width: size, height: size)

            case .waxing:
                Circle()
                    .fill(ThemeTokens.surfaceSubtle)
                    .frame(width: size, height: size)
                CrescentShape(isWaxing: true)
                    .fill(ThemeTokens.gold)
                    .frame(width: size, height: size)

            case .waning:
                Circle()
                    .fill(ThemeTokens.surfaceSubtle)
                    .frame(width: size, height: size)
                CrescentShape(isWaxing: false)
                    .fill(ThemeTokens.gold)
                    .frame(width: size, height: size)
            }
        }
        .frame(width: size, height: size)
    }
}

private struct CrescentShape: Shape {
    let isWaxing: Bool

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let r = min(rect.width, rect.height) / 2
        let center = CGPoint(x: rect.midX, y: rect.midY)
        path.addArc(
            center: center,
            radius: r,
            startAngle: .degrees(isWaxing ? -90 : 90),
            endAngle: .degrees(isWaxing ? 90 : 270),
            clockwise: false
        )
        path.addQuadCurve(
            to: CGPoint(x: center.x, y: center.y - r),
            control: CGPoint(x: center.x + (isWaxing ? -r * 0.35 : r * 0.35), y: center.y)
        )
        path.closeSubpath()
        return path
    }
}
