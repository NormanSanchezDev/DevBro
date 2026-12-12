import SwiftUI

/// Shadow blur and offset tokens in points.
///
/// Use the `card` pair for elevated surfaces and the `glow` pair for decorative
/// illustrations. The caller chooses the shadow color.
///
/// ## Example
///
/// ```swift
/// RoundedRectangle(cornerRadius: DBRadius.radius24)
///     .shadow(
///         color: .black.opacity(0.1),
///         radius: DBShadow.cardRadius,
///         x: 0,
///         y: DBShadow.cardOffset
///     )
/// ```
public enum DBShadow {
    /// The blur radius of a card shadow.
    public static let cardRadius: CGFloat = 10
    /// The vertical offset of a card shadow.
    public static let cardOffset: CGFloat = 5
    /// The blur radius of a colored glow.
    public static let glowRadius: CGFloat = 28
    /// The vertical offset of a colored glow.
    public static let glowOffset: CGFloat = 12
}
