import SwiftUI

/// The two visual treatments documented by the Sakuga VFX button.
public enum SakugaButtonVariant: Sendable, Equatable {
    case primary
    case secondary
}

/// A native SwiftUI button with a squash, impact frame, and hand-drawn-style effects.
///
/// The state change and action are provided by SwiftUI's real `Button`; effects are
/// decorative and remain independent of the action's result.
public struct SakugaButton<Label: View>: View {
    private let variant: SakugaButtonVariant
    private let action: () -> Void
    private let label: Label
    @Binding private var isComplete: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var isImpactFrame = false
    @State private var isRebounding = false
    @State private var impactStartedAt: Date?
    @State private var reactionID = 0

    public init(
        variant: SakugaButtonVariant = .primary,
        isComplete: Binding<Bool> = .constant(false),
        action: @escaping () -> Void,
        @ViewBuilder label: () -> Label
    ) {
        self.variant = variant
        self._isComplete = isComplete
        self.action = action
        self.label = label()
    }

    /// Convenience initializer for a text button.
    public init(
        _ title: String,
        variant: SakugaButtonVariant = .primary,
        isComplete: Binding<Bool> = .constant(false),
        action: @escaping () -> Void
    ) where Label == Text {
        self.init(variant: variant, isComplete: isComplete, action: action) {
            Text(title)
        }
    }

    public var body: some View {
        ZStack {
            Button(action: performAction) {
                buttonFace
                    .scaleEffect(x: isImpactFrame ? 1.24 : 1, y: isImpactFrame ? 0.96 : 1, anchor: .center)
                    .rotationEffect(.degrees(isImpactFrame ? -5 : 0))
                    .animation(.spring(response: 0.32, dampingFraction: 0.48), value: isImpactFrame)
                .scaleEffect(
                    x: isRebounding ? 0.9 : 1,
                    y: isRebounding ? 1.16 : 1,
                    anchor: .center
                )
                .animation(.spring(response: 0.28, dampingFraction: 0.46), value: isRebounding)
            }
            .buttonStyle(SakugaButtonPressStyle(variant: variant))
            .accessibilityAddTraits(.isButton)
        }
        .background {
            effectCanvas
                .frame(width: 320, height: 250)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }

    private var buttonFace: some View {
        ZStack {
            RoundedRectangle(cornerRadius: SakugaTheme.buttonCornerRadius)
                .fill(isImpactFrame ? SakugaTheme.ink : SakugaTheme.paper)

            HStack(spacing: isComplete ? 7 : 0) {
                label
                    .font(.system(size: 19, weight: .heavy, design: .rounded).italic())
                    .tracking(-0.2)

                if isComplete && variant == .primary {
                    Image(systemName: "checkmark")
                        .font(.system(size: 16, weight: .black))
                        .foregroundStyle(SakugaTheme.accent)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .foregroundStyle(isImpactFrame ? SakugaTheme.paper : SakugaTheme.ink)
            .padding(.horizontal, 30)
            .padding(.vertical, 14)
        }
        .overlay {
            RoundedRectangle(cornerRadius: SakugaTheme.buttonCornerRadius)
                .stroke(SakugaTheme.ink, lineWidth: SakugaTheme.buttonBorderWidth)
        }
        .background {
            RoundedRectangle(cornerRadius: SakugaTheme.buttonCornerRadius)
                .fill(SakugaTheme.lavender)
                .offset(x: 6, y: 7)
        }
        .fixedSize()
    }

    private var effectCanvas: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: impactStartedAt == nil)) { timeline in
            Canvas { context, size in
                guard let impactStartedAt else { return }
                let elapsed = timeline.date.timeIntervalSince(impactStartedAt)
                guard elapsed >= 0, elapsed < 1.05 else { return }
                SakugaImpactDrawing.draw(
                    in: &context,
                    size: size,
                    elapsed: elapsed,
                    variant: variant
                )
            }
        }
    }

    private func performAction() {
        if !reduceMotion {
            reactionID += 1
            let thisReaction = reactionID
            impactStartedAt = Date()
            isRebounding = false
            isImpactFrame = true

            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(190))
                guard thisReaction == reactionID else { return }
                isImpactFrame = false
                isRebounding = true
                try? await Task.sleep(for: .milliseconds(150))
                guard thisReaction == reactionID else { return }
                isRebounding = false
                try? await Task.sleep(for: .milliseconds(900))
                guard thisReaction == reactionID else { return }
                impactStartedAt = nil
            }
        }
        action()
    }
}

/// Shared paper, ink, lavender, violet, and accent colors for SakugaSwift controls.
public enum SakugaTheme {
    public static let paper = Color.white
    public static let ink = Color(red: 29 / 255, green: 26 / 255, blue: 74 / 255)
    public static let lavender = Color(red: 184 / 255, green: 179 / 255, blue: 1)
    public static let violet = Color(red: 143 / 255, green: 141 / 255, blue: 247 / 255)
    public static let accent = Color(red: 1, green: 95 / 255, blue: 168 / 255)
    public static let buttonCornerRadius: CGFloat = 15
    public static let buttonBorderWidth: CGFloat = 3.2
}

private struct SakugaButtonPressStyle: ButtonStyle {
    let variant: SakugaButtonVariant
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(
                x: configuration.isPressed ? (reduceMotion ? 0.98 : (variant == .primary ? 1.24 : 1.12)) : 1,
                y: configuration.isPressed ? (reduceMotion ? 0.98 : (variant == .primary ? 0.5 : 0.72)) : 1,
                anchor: .center
            )
            .animation(reduceMotion ? nil : .spring(response: 0.22, dampingFraction: 0.42), value: configuration.isPressed)
    }
}

enum SakugaImpactDrawing {
    static func draw(
        in context: inout GraphicsContext,
        size: CGSize,
        elapsed: TimeInterval,
        variant: SakugaButtonVariant
    ) {
        let center = CGPoint(x: size.width / 2, y: size.height / 2 + 2)
        if variant == .secondary {
            drawWedges(in: &context, around: center, progress: min(elapsed / 0.35, 1), count: 3, radius: 34)
            return
        }

        drawWedges(in: &context, around: center, progress: min(elapsed / 0.48, 1), count: 8, radius: 98)
        drawBurst(in: &context, around: center, progress: min(elapsed / 0.48, 1))
        drawCrystals(in: &context, around: center, elapsed: elapsed)
        drawSmoke(in: &context, around: center, elapsed: elapsed)
        drawSoundEffect(in: &context, around: center, elapsed: elapsed)
    }

    private static func drawWedges(
        in context: inout GraphicsContext,
        around center: CGPoint,
        progress: Double,
        count: Int,
        radius: CGFloat
    ) {
        guard progress > 0 else { return }
        for index in 0..<count {
            let angle = -CGFloat.pi / 2 + CGFloat(index) * 2 * .pi / CGFloat(count)
            let inner = radius * (0.72 + 0.28 * progress)
            let outer = radius * (1.12 + 0.35 * progress)
            var path = Path()
            path.move(to: point(center, radius: inner, angle: angle - 0.035))
            path.addLine(to: point(center, radius: outer, angle: angle))
            path.addLine(to: point(center, radius: inner, angle: angle + 0.035))
            path.closeSubpath()
            context.fill(path, with: .color(SakugaTheme.accent))
        }
    }

    private static func drawBurst(in context: inout GraphicsContext, around center: CGPoint, progress: Double) {
        guard progress > 0, progress < 1 else { return }
        let eased = 1 - pow(1 - progress, 3)
        let outerRadius = 78 * eased
        let innerRadius = outerRadius * 0.42
        var burst = Path()
        for index in 0..<34 {
            let angle = -CGFloat.pi / 2 + CGFloat(index) * 2 * .pi / 34
            let radius = index.isMultiple(of: 2) ? outerRadius : innerRadius
            let next = point(center, radius: radius, angle: angle)
            if index == 0 { burst.move(to: next) } else { burst.addLine(to: next) }
        }
        burst.closeSubpath()
        context.fill(burst, with: .color(SakugaTheme.lavender))
        context.stroke(burst, with: .color(SakugaTheme.violet), lineWidth: 2.4)
    }

    private static func drawCrystals(in context: inout GraphicsContext, around center: CGPoint, elapsed: TimeInterval) {
        guard elapsed < 0.95 else { return }
        let progress = elapsed / 0.95
        for index in 0..<11 {
            let angle = CGFloat(index) * 2 * .pi / 11 - .pi / 2
            let distance = 20 + 92 * progress
            let drift = CGFloat(elapsed * elapsed) * 100
            let origin = point(center, radius: distance, angle: angle)
            let tip = CGPoint(x: origin.x + cos(angle) * 11, y: origin.y + sin(angle) * 11 + drift)
            let side = CGPoint(x: -sin(angle) * 5, y: cos(angle) * 5)
            var shard = Path()
            shard.move(to: tip)
            shard.addLine(to: CGPoint(x: origin.x + side.x, y: origin.y + side.y + drift))
            shard.addLine(to: CGPoint(x: origin.x - side.x, y: origin.y - side.y + drift))
            shard.closeSubpath()
            context.fill(shard, with: .color(index.isMultiple(of: 3) ? SakugaTheme.accent : SakugaTheme.paper))
            context.stroke(shard, with: .color(SakugaTheme.ink), lineWidth: 1.5)
        }
    }

    private static func drawSmoke(in context: inout GraphicsContext, around center: CGPoint, elapsed: TimeInterval) {
        guard elapsed > 0.2, elapsed < 1.05 else { return }
        let progress = min((elapsed - 0.2) / 0.85, 1)
        for index in 0..<4 {
            let side: CGFloat = index.isMultiple(of: 2) ? -1 : 1
            let ring = CGFloat(index + 1)
            let x = center.x + side * (38 + ring * 16) + CGFloat(progress) * side * 25
            let y = center.y + (index < 2 ? -23 : 24) - CGFloat(progress) * 35
            let radius = max(1, (13 - ring * 2) * (1 - progress * 0.72))
            let rect = CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)
            context.fill(Path(ellipseIn: rect), with: .color(SakugaTheme.paper))
            context.stroke(Path(ellipseIn: rect), with: .color(SakugaTheme.violet), lineWidth: 2)
        }
    }

    private static func drawSoundEffect(in context: inout GraphicsContext, around center: CGPoint, elapsed: TimeInterval) {
        guard elapsed < 0.85 else { return }
        let scale = min(1, elapsed / 0.14) * (1 - max(0, elapsed - 0.55) / 0.3)
        let lettering = Text("ドン!")
            .font(.system(size: max(1, 36 * scale), weight: .black, design: .rounded))
            .foregroundStyle(SakugaTheme.ink)
        context.draw(lettering, at: CGPoint(x: center.x + 6, y: center.y - 74), anchor: .center)
    }

    private static func point(_ center: CGPoint, radius: CGFloat, angle: CGFloat) -> CGPoint {
        CGPoint(x: center.x + cos(angle) * radius, y: center.y + sin(angle) * radius)
    }
}
