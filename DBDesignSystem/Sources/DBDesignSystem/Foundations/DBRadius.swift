import SwiftUI

/// Corner-radius tokens in points.
///
/// The number in a token's name is its value. ``pill`` rounds short views into a capsule.
///
/// ## Example
///
/// ```swift
/// RoundedRectangle(cornerRadius: DBRadius.radius14, style: .continuous)
/// ```
public enum DBRadius {
    public static let radius4: CGFloat = 4
    public static let radius8: CGFloat = 8
    public static let radius10: CGFloat = 10
    public static let radius12: CGFloat = 12
    public static let radius14: CGFloat = 14
    public static let radius16: CGFloat = 16
    public static let radius18: CGFloat = 18
    public static let radius24: CGFloat = 24
    public static let radius44: CGFloat = 44
    /// A radius of 100 points, larger than half the height of the controls that use it.
    public static let pill: CGFloat = 100
}
