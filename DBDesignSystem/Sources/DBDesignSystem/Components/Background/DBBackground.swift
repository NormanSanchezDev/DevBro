//
//  DBBackground.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 10/12/26.
//

import SwiftUI

/// Places content over a themed background with decorative ambient lines.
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
    ///   - isAnimated: Whether the ambient lines move.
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
            DBAmbientLines(
                isDark: theme.colorScheme == .dark,
                isAnimated: isAnimated
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            content
        }
    }
    
}

// MARK: - Ambient Lines

private struct DBAmbientLines: View {
    
    @Environment(\.accessibilityReduceMotion)
    
    private var reduceMotion
    let isDark: Bool
    let isAnimated: Bool
    
    var body: some View {
        TimelineView(
            .animation(
                minimumInterval: 1.0 / 30.0,
                paused: !isAnimated || reduceMotion
            )
        ) { timeline in
            Canvas { context, size in
                let time = timeline.date.timeIntervalSinceReferenceDate
                drawLines(
                    context: &context,
                    size: size,
                    time: isAnimated && !reduceMotion ? time : 0
                )
            }
        }
    }
    
    private func drawLines(
        context: inout GraphicsContext,
        size: CGSize,
        time: TimeInterval
    ) {
        guard size.width > 0, size.height > 0 else {
            return
        }
        let colors: [Color] = [
            Color(red: 0.43, green: 0.30, blue: 0.85),
            Color(red: 0.62, green: 0.43, blue: 0.95),
            Color(red: 0.79, green: 0.53, blue: 0.84)
        ]
        for index in 0..<9 {
            let line = index
            let phase = Double(line) * 0.65
            let movement = sin(
                time * 0.055 + phase
            ) * 18
            let verticalOffset = CGFloat(line) * 42
            var path = Path()
            path.move(
                to: CGPoint(
                    x: -size.width * 0.25,
                    y: size.height * 0.15
                    + verticalOffset
                    + movement
                )
            )
            path.addCurve(
                to: CGPoint(
                    x: size.width * 1.25,
                    y: size.height * 0.55
                    + verticalOffset
                    - movement
                ),
                control1: CGPoint(
                    x: size.width * 0.25,
                    y: size.height * 0.05
                    + verticalOffset
                    + movement
                ),
                control2: CGPoint(
                    x: size.width * 0.75,
                    y: size.height * 0.85
                    + verticalOffset
                    - movement
                )
            )
            let opacity = isDark
            ? 0.24 + Double(line % 3) * 0.03
            : 0.20 + Double(line % 3) * 0.03
            let color = colors[line % colors.count]
                .opacity(opacity)
            context.stroke(
                path,
                with: .color(color),
                style: StrokeStyle(
                    lineWidth: line.isMultiple(of: 3) ? 1.5 : 1,
                    lineCap: .round
                )
            )
        }
    }
    
    public struct DBBackground<Content: View>: View {
        @Environment(\.colorScheme) private var colorScheme
        private let isAnimated: Bool
        private let content: Content
        public init(
            isAnimated: Bool = true,
            @ViewBuilder content: () -> Content
        ) {
            self.isAnimated = isAnimated
            self.content = content()
        }
        public var body: some View {
            ZStack {
                backgroundColor
                    .ignoresSafeArea()
                DBAmbientLines(
                    isDark: colorScheme == .dark,
                    isAnimated: isAnimated
                )
                .ignoresSafeArea()
                .allowsHitTesting(false)
                .accessibilityHidden(true)
                content
            }
        }
        private var backgroundColor: Color {
            colorScheme == .dark
            ? Color(
                red: 0.055,
                green: 0.043,
                blue: 0.105
            )
            : Color(
                red: 0.980,
                green: 0.976,
                blue: 0.996
            )
        }
    }
    
    // MARK: - Ambient Lines
    
    private struct DBAmbientLines: View {
        @Environment(\.accessibilityReduceMotion)
        private var reduceMotion
        let isDark: Bool
        let isAnimated: Bool
        var body: some View {
            TimelineView(
                .animation(
                    minimumInterval: 1.0 / 30.0,
                    paused: !isAnimated || reduceMotion
                )
            ) { timeline in
                Canvas { context, size in
                    let time = timeline.date.timeIntervalSinceReferenceDate
                    drawLines(
                        context: &context,
                        size: size,
                        time: isAnimated && !reduceMotion ? time : 0
                    )
                }
            }
        }
        private func drawLines(
            context: inout GraphicsContext,
            size: CGSize,
            time: TimeInterval
        ) {
            guard size.width > 0, size.height > 0 else {
                return
            }
            let colors: [Color] = [
                Color(red: 0.43, green: 0.30, blue: 0.85),
                Color(red: 0.62, green: 0.43, blue: 0.95),
                Color(red: 0.79, green: 0.53, blue: 0.84)
            ]
            for index in 0..<9 {
                let line = index
                let phase = Double(line) * 0.65
                let movement = sin(
                    time * 0.055 + phase
                ) * 18
                let verticalOffset = CGFloat(line) * 42
                var path = Path()
                path.move(
                    to: CGPoint(
                        x: -size.width * 0.25,
                        y: size.height * 0.15
                        + verticalOffset
                        + movement
                    )
                )
                path.addCurve(
                    to: CGPoint(
                        x: size.width * 1.25,
                        y: size.height * 0.55
                        + verticalOffset
                        - movement
                    ),
                    control1: CGPoint(
                        x: size.width * 0.25,
                        y: size.height * 0.05
                        + verticalOffset
                        + movement
                    ),
                    control2: CGPoint(
                        x: size.width * 0.75,
                        y: size.height * 0.85
                        + verticalOffset
                        - movement
                    )
                )
                let opacity = isDark
                ? 0.025 + Double(line % 3) * 0.008
                : 0.055 + Double(line % 3) * 0.015
                let color = colors[line % colors.count]
                    .opacity(opacity)
                context.stroke(
                    path,
                    with: .color(color),
                    style: StrokeStyle(
                        lineWidth: line.isMultiple(of: 3) ? 1.2 : 0.65,
                        lineCap: .round
                    )
                )
            }
        }
        
    }
    
}

#if DEBUG
#Preview {
    VStack {
        DBBackground {
            DBText(model: .init(LocalizedStringKey("Exanmple")))
        }
    }
}
#endif
