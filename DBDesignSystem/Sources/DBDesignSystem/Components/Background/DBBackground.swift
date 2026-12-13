//
//  DBBackground.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 10/12/26.
//

import SwiftUI

/// Places content over a themed background with a flowing mesh of wave lines.
///
/// The background ignores the safe area; the content respects it. The lines are hidden
/// from assistive technologies and stay still when Reduce Motion is enabled.
///
/// ## Example
///
/// ```swift
/// DBBackground(isAnimated: false) {
///     DBText(model: .init("main_title", type: .title, bundle: .module))
/// }
/// ```
public struct DBBackground<Content: View>: View {
    @Environment(\.dbTheme) private var theme

    private let isAnimated: Bool
    private let content: Content

    /// Creates the background around the content.
    ///
    /// - Parameters:
    ///   - isAnimated: Whether the wave lines move.
    ///   - content: The views drawn over the background.
    public init(
        isAnimated: Bool = true,
        @ViewBuilder content: () -> Content
    ) {
        self.isAnimated = isAnimated
        self.content = content()
    }

    public var body: some View {
        ZStack {
            theme.colors.background
                .ignoresSafeArea()
            DBWaveMesh(
                color: theme.colorScheme == .dark ? theme.colors.accent : theme.colors.secondary,
                isAnimated: isAnimated
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            content
        }
    }
}

// MARK: - Wave Mesh

/// Draws thin interfering waves bundled around the vertical center.
private struct DBWaveMesh: View {
    private static let lineCount = 45
    private static let steps = 80
    private static let speed = 0.25
    private static let complexity = 1.8
    private static let amplitude = 0.35
    private static let spread = 0.2
    private static let overscan = 0.05
    private static let opacity = 0.12
    private static let lineWidth: CGFloat = 0.8
    private static let framesPerSecond = 30.0

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let color: Color
    let isAnimated: Bool

    private var moves: Bool { isAnimated && !reduceMotion }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / Self.framesPerSecond, paused: !moves)) { timeline in
            Canvas { context, size in
                let time = moves ? timeline.date.timeIntervalSinceReferenceDate * Self.speed : 0
                for line in 0..<Self.lineCount {
                    context.stroke(
                        wave(line: line, time: time, size: size),
                        with: .color(color.opacity(Self.opacity)),
                        lineWidth: Self.lineWidth
                    )
                }
            }
        }
    }

    private func wave(line: Int, time: Double, size: CGSize) -> Path {
        let progress = Double(line) / Double(Self.lineCount)
        let phase = progress * .pi * 3.5
        let center = size.height * (0.5 + (progress - 0.5) * Self.spread)
        let height = size.height * Self.amplitude * (0.3 + progress * 0.7) * 0.4

        let points = (0...Self.steps).map { step in
            let x = Double(step) / Double(Self.steps)
            let primary = sin(x * .pi * Self.complexity + time + phase)
            let secondary = cos(x * .pi * Self.complexity * 1.4 - time * 0.6 + phase * 0.7)
            return CGPoint(
                x: (x * (1 + Self.overscan * 2) - Self.overscan) * size.width,
                y: center + (primary + secondary * 0.5) * height
            )
        }
        return Path { $0.addLines(points) }
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    DBBackground {
        DBText(model: .init("Example", type: .title))
    }
}
#endif
