import SwiftUI
import ImageIO

/// Sakuga switch: inked capsule track, lavender offset cel, and pink impact flash.
public struct SakugaToggle: View {
    private let title: String
    @Binding private var isOn: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var frame = 0
    @State private var animationTask: Task<Void, Never>?
    public init(_ title: String, isOn: Binding<Bool>) { self.title = title; self._isOn = isOn }
    public var body: some View {
        VStack(spacing: 0) {
            Button(action: flip) {
                ToggleSpriteFrame(index: frame)
                    .frame(width: 150, height: 162.5)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(title)
            .accessibilityValue(isOn ? "On" : "Off")
            .accessibilityAddTraits(.isButton)
            Text(title).font(.system(size: 15, weight: .heavy, design: .rounded)).foregroundStyle(SakugaTheme.ink)
                .padding(.top, 4)
        }
        .onChange(of: isOn) { _, on in frame = on ? 42 : 0 }
        .onDisappear { animationTask?.cancel() }
    }
    private func flip() {
        let turningOn = !isOn
        isOn = turningOn
        animationTask?.cancel()
        let sequence = turningOn ? Array(0...42) : Array((0...11).reversed())
        guard !reduceMotion else { frame = sequence.last ?? 0; return }
        animationTask = Task { @MainActor in
            for index in sequence {
                guard !Task.isCancelled else { return }
                frame = index
                try? await Task.sleep(for: .milliseconds(33))
            }
        }
    }
}

/// Native SwiftUI sprite-sheet renderer for the 43 painted reference toggle frames.
private struct ToggleSpriteFrame: View {
    let index: Int
    var body: some View {
        let col = index % 8
        let row = index / 8
        let cropRect = CGRect(x: col * 300, y: row * 325, width: 300, height: 325)
        Group {
            if let crop = Self.sheet?.cropping(to: cropRect) {
                Image(decorative: crop, scale: 2, orientation: .up)
                    .resizable().interpolation(.high)
            } else {
                // Keep a visible fallback if the bundled art cannot be decoded.
                Capsule().fill(SakugaTheme.lavender)
                    .overlay(Capsule().stroke(SakugaTheme.ink, lineWidth: 3))
                    .overlay(Circle().fill(.white).overlay(Circle().stroke(SakugaTheme.ink, lineWidth: 2)).padding(4), alignment: index < 6 ? .leading : .trailing)
            }
        }
        .frame(width: 150, height: 162.5)
        .accessibilityHidden(true)
    }

    private static let sheet: CGImage? = {
        guard let url = Bundle.module.url(forResource: "SakugaToggleFrames", withExtension: "png"),
              let source = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
        return CGImageSourceCreateImageAtIndex(source, 0, nil)
    }()
}

/// Native checkbox with an inked tick and Sakuga slash, shard, and lettering effects.
public struct SakugaCheckbox: View {
    private let title: String
    @Binding private var checked: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var effectStartedAt: Date?
    @State private var reactionID = 0

    public init(_ title: String, isChecked: Binding<Bool>) {
        self.title = title
        self._checked = isChecked
    }

    public var body: some View {
        Button(action: toggle) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 9)
                        .fill(checked ? SakugaTheme.accent : .white)
                    RoundedRectangle(cornerRadius: 9)
                        .stroke(SakugaTheme.ink, lineWidth: 3)
                    if checked {
                        TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: effectStartedAt == nil)) { timeline in
                            CheckmarkShape(progress: checkmarkProgress(at: timeline.date))
                                .stroke(.white, style: StrokeStyle(lineWidth: 3.6, lineCap: .round, lineJoin: .round))
                                .padding(7)
                        }
                    }
                }
                .frame(width: 38, height: 38)
                .background {
                    RoundedRectangle(cornerRadius: 9)
                        .fill(SakugaTheme.lavender)
                        .offset(x: 5, y: 6)
                }
                Text(title)
                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                    .foregroundStyle(SakugaTheme.ink)
            }
            .padding(.horizontal, 4)
            .padding(.vertical, 5)
            .contentShape(Rectangle())
            .overlay {
                GeometryReader { proxy in
                    checkboxEffects
                        .frame(width: 260, height: 160, alignment: .topLeading)
                        .offset(x: -20, y: -60)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityValue(checked ? "Checked" : "Unchecked")
        .accessibilityAddTraits(checked ? .isSelected : [])
    }

    private func checkmarkProgress(at date: Date) -> CGFloat {
        guard let effectStartedAt, checked, !reduceMotion else { return 1 }
        return min(1, max(0, date.timeIntervalSince(effectStartedAt) / 0.24))
    }

    private var checkboxEffects: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: effectStartedAt == nil)) { timeline in
            Canvas { context, size in
                guard let effectStartedAt else { return }
                let elapsed = timeline.date.timeIntervalSince(effectStartedAt)
                guard elapsed >= 0, elapsed < (checked ? 0.9 : 0.4) else { return }
                let center = CGPoint(x: 43, y: 84)
                if checked {
                    drawCheckEffects(in: &context, center: center, elapsed: elapsed)
                } else {
                    drawUncheckPuff(in: &context, center: center, elapsed: elapsed)
                }
            }
        }
    }

    private func toggle() {
        checked.toggle()
        reactionID += 1
        let thisReaction = reactionID
        guard !reduceMotion else {
            effectStartedAt = nil
            return
        }
        effectStartedAt = Date()
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(950))
            guard thisReaction == reactionID else { return }
            effectStartedAt = nil
        }
    }

    private func drawCheckEffects(in context: inout GraphicsContext, center: CGPoint, elapsed: TimeInterval) {
        let slashProgress = min(elapsed / 0.5, 1)
        for (index, slash) in [(-0.42, 150.0, 13.0, 8.0, 2.0), (2.72, 110.0, 7.0, -6.0, 12.0)].enumerated() {
            let (angle, length, thickness, dx, dy) = slash
            let progress = min(1, max(0, (elapsed - Double(index) * 0.04) / 0.22))
            var path = Path()
            let start = CGPoint(x: center.x + dx - cos(angle) * length * progress * 0.5, y: center.y + dy - sin(angle) * length * progress * 0.5)
            let finish = CGPoint(x: center.x + dx + cos(angle) * length * progress * 0.5, y: center.y + dy + sin(angle) * length * progress * 0.5)
            path.move(to: start)
            path.addLine(to: finish)
            context.stroke(path, with: .color(SakugaTheme.accent.opacity(1 - slashProgress * 0.85)), style: StrokeStyle(lineWidth: thickness * (1 - slashProgress * 0.5), lineCap: .round))
        }

        let shardProgress = min(1, elapsed / 0.62)
        for index in 0..<6 {
            let angle = Double(index) * .pi / 3 - .pi / 2
            let distance = 12 + 62 * shardProgress
            let point = CGPoint(x: center.x + cos(angle) * distance, y: center.y + sin(angle) * distance + 35 * shardProgress * shardProgress)
            var shard = Path()
            shard.move(to: point)
            shard.addLine(to: CGPoint(x: point.x - 4, y: point.y + 8))
            shard.addLine(to: CGPoint(x: point.x + 4, y: point.y + 5))
            shard.closeSubpath()
            context.fill(shard, with: .color(index.isMultiple(of: 2) ? SakugaTheme.accent : SakugaTheme.paper))
            context.stroke(shard, with: .color(SakugaTheme.ink), lineWidth: 1.2)
        }

        let letteringOpacity = max(0, 1 - elapsed / 0.88)
        if letteringOpacity > 0 {
            let lettering = Text("ズザッ")
                .font(.system(size: 24, weight: .black, design: .rounded))
                .foregroundColor(SakugaTheme.ink.opacity(letteringOpacity))
            context.draw(lettering, at: CGPoint(x: center.x + 67, y: center.y - 39), anchor: .center)
        }

        if elapsed > 0.38 && elapsed < 0.78 {
            let progress = (elapsed - 0.38) / 0.4
            let radius = 8 * (1 - progress)
            var glint = Path()
            glint.move(to: CGPoint(x: center.x + 47, y: center.y - 25 - radius))
            glint.addLine(to: CGPoint(x: center.x + 47, y: center.y - 25 + radius))
            glint.move(to: CGPoint(x: center.x + 47 - radius, y: center.y - 25))
            glint.addLine(to: CGPoint(x: center.x + 47 + radius, y: center.y - 25))
            context.stroke(glint, with: .color(SakugaTheme.accent.opacity(1 - progress)), lineWidth: 2)
        }
    }

    private func drawUncheckPuff(in context: inout GraphicsContext, center: CGPoint, elapsed: TimeInterval) {
        let progress = elapsed / 0.4
        for index in 0..<3 {
            let angle = Double(index) * 2 * .pi / 3 - .pi / 2
            let distance = 8 + 26 * progress
            let point = CGPoint(x: center.x + cos(angle) * distance, y: center.y + sin(angle) * distance)
            let radius = 5 * (1 - progress)
            let rect = CGRect(x: point.x - radius, y: point.y - radius, width: radius * 2, height: radius * 2)
            context.fill(Path(ellipseIn: rect), with: .color(SakugaTheme.lavender.opacity(1 - progress)))
            context.stroke(Path(ellipseIn: rect), with: .color(SakugaTheme.ink.opacity(1 - progress)), lineWidth: 1)
        }
    }
}

private struct CheckmarkShape: Shape {
    var progress: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let start = CGPoint(x: rect.minX, y: rect.midY)
        let bend = CGPoint(x: rect.minX + rect.width * 0.36, y: rect.maxY)
        let end = CGPoint(x: rect.maxX, y: rect.minY)
        let firstLength = hypot(bend.x - start.x, bend.y - start.y)
        let secondLength = hypot(end.x - bend.x, end.y - bend.y)
        let total = firstLength + secondLength
        let drawLength = total * progress
        path.move(to: start)
        if drawLength <= firstLength {
            let t = drawLength / firstLength
            path.addLine(to: CGPoint(x: start.x + (bend.x - start.x) * t, y: start.y + (bend.y - start.y) * t))
        } else {
            path.addLine(to: bend)
            let t = min(1, (drawLength - firstLength) / secondLength)
            path.addLine(to: CGPoint(x: bend.x + (end.x - bend.x) * t, y: bend.y + (end.y - bend.y) * t))
        }
        return path
    }
}

/// Choice control with an inked ring and pink center impact.
public struct SakugaRadio<Value: Hashable>: View {
    private let title: String
    private let value: Value
    @Binding private var selection: Value
    @State private var hit = false
    public init(_ title: String, value: Value, selection: Binding<Value>) { self.title = title; self.value = value; self._selection = selection }
    public var body: some View {
        Button {
            withAnimation(.spring(response: 0.24, dampingFraction: 0.38)) { selection = value; hit = true }
            Task { @MainActor in try? await Task.sleep(for: .milliseconds(240)); hit = false }
        } label: {
            HStack(spacing: 11) {
                ZStack { Circle().fill(.white); Circle().stroke(SakugaTheme.ink, lineWidth: 3); if selection == value { Circle().fill(SakugaTheme.accent).padding(5).scaleEffect(hit ? 1.28 : 1) } }.frame(width: 25, height: 25)
                Text(title).font(.system(size: 16, weight: .heavy, design: .rounded)).foregroundStyle(SakugaTheme.ink)
            }.padding(10).background(RoundedRectangle(cornerRadius: 13).fill(SakugaTheme.lavender.opacity(selection == value ? 0.9 : 0.45)))
        }.buttonStyle(.plain).accessibilityAddTraits(selection == value ? .isSelected : [])
    }
}

/// Custom range slider with a drawn ink track, afterimage, and oversized pink thumb.
public struct SakugaSlider: View {
    private let title: String?
    private let range: ClosedRange<Double>
    @Binding private var value: Double
    @State private var dragging = false
    public init(_ title: String? = nil, value: Binding<Double>, in range: ClosedRange<Double> = 0...1) { self.title = title; self._value = value; self.range = range }
    private var fraction: CGFloat { CGFloat((value - range.lowerBound) / (range.upperBound - range.lowerBound)) }
    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            if let title { HStack { Text(title); Spacer(); Text(value.formatted(.number.precision(.fractionLength(0...2)))) }.font(.system(size: 15, weight: .heavy, design: .rounded)).foregroundStyle(SakugaTheme.ink) }
            GeometryReader { geo in
                let x = 12 + (geo.size.width - 24) * fraction
                ZStack(alignment: .leading) {
                    Capsule().fill(SakugaTheme.lavender).frame(height: 13).offset(y: 4)
                    Capsule().fill(Color.white).overlay(Capsule().stroke(SakugaTheme.ink, lineWidth: 2.5)).frame(height: 11)
                    Capsule().fill(SakugaTheme.accent).frame(width: max(12, (geo.size.width - 24) * fraction), height: 7).padding(.leading, 2)
                    Circle().fill(SakugaTheme.lavender).frame(width: 29, height: 29).offset(x: x - 14, y: 4)
                    Circle().fill(SakugaTheme.accent).overlay(Circle().stroke(SakugaTheme.ink, lineWidth: 2.5)).frame(width: 25, height: 25).scaleEffect(dragging ? 1.22 : 1).offset(x: x - 12.5)
                    if dragging { Text("ビュン!").font(.system(size: 13, weight: .black, design: .rounded)).foregroundStyle(SakugaTheme.accent).offset(x: x - 20, y: -23) }
                }.frame(maxHeight: .infinity).contentShape(Rectangle()).gesture(DragGesture(minimumDistance: 0).onChanged { g in dragging = true; value = range.lowerBound + Double(max(0, min(1, (g.location.x - 12) / (geo.size.width - 24)))) * (range.upperBound - range.lowerBound) }.onEnded { _ in dragging = false })
            }.frame(height: 44).accessibilityElement().accessibilityLabel(title ?? "Value").accessibilityValue(value.formatted())
        }.frame(maxWidth: .infinity)
    }
}
