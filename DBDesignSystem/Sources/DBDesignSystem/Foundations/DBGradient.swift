import SwiftUI

/// Brand gradient and layered gradients for the cover treatment.
///
/// The cover stacks ``coverBase`` and then ``coverGlow`` over a dark surface.
///
/// ## Example
///
/// ```swift
/// ZStack {
///     DBColor.Neutral.background
///     DBGradient.coverBase
///     DBGradient.coverGlow
/// }
/// .ignoresSafeArea()
/// ```
public enum DBGradient {
    /// A top-to-bottom gradient between the accent and indigo violets.
    public static let brand = LinearGradient(
        colors: [DBColor.Violet.accent, DBColor.Violet.indigo],
        startPoint: UnitPoint(x: 0.497, y: 0),
        endPoint: UnitPoint(x: 0.503, y: 1)
    )

    /// The electric violet fade that starts past the middle of the cover.
    public static let coverBase = LinearGradient(
        stops: [
            .init(color: DBColor.Violet.electric.opacity(0), location: 0.54383),
            .init(color: DBColor.Violet.electric.opacity(0.22), location: 0.93827),
        ],
        startPoint: UnitPoint(x: 0.495, y: 0),
        endPoint: UnitPoint(x: 0.505, y: 1)
    )

    /// The soft glow near the top-trailing corner of the cover.
    public static let coverGlow = EllipticalGradient(
        colors: [DBColor.Violet.glow.opacity(0.3), DBColor.Violet.glow.opacity(0)],
        center: UnitPoint(x: 0.78, y: 0.15),
        endRadiusFraction: 0.35
    )
}
