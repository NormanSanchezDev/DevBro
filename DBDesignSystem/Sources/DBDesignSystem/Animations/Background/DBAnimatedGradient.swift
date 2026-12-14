//
//  DBAnimatedGradient.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 13/12/26.
//

import SwiftUI

/// A slowly moving mesh of the brand violets that fills the space it is given.
///
/// The mesh stays still when Reduce Motion is enabled.
///
/// ## Example
///
/// ```swift
/// DBAnimatedGradient()
///     .frame(height: DBSize.size200)
/// ```
public struct DBAnimatedGradient: View {
    private static let speed = 0.3
    private static let drift: Float = 0.15
    private static let framesPerSecond = 30.0

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Creates the gradient.
    public init() {}

    public var body: some View {
        TimelineView(.animation(minimumInterval: 1 / Self.framesPerSecond, paused: reduceMotion)) { timeline in
            mesh(time: reduceMotion ? 0 : timeline.date.timeIntervalSinceReferenceDate * Self.speed)
        }
    }

    private func mesh(time: Double) -> MeshGradient {
        MeshGradient(
            width: 3,
            height: 3,
            points: [
                [0, 0], [0.5, 0], [1, 0],
                [0, 0.5],
                [0.5 + Self.drift * Float(sin(time)), 0.5 + Self.drift * Float(cos(time))],
                [1, 0.5],
                [0, 1], [0.5, 1], [1, 1]
            ],
            colors: [
                DBColor.Violet.intense, DBColor.Violet.indigo, DBColor.Violet.electric,
                DBColor.Violet.indigo, DBColor.Violet.electric, DBColor.Violet.intense,
                DBColor.Violet.deep, DBColor.Violet.intense, DBColor.Violet.indigo
            ]
        )
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    DBAnimatedGradient()
}
#endif
