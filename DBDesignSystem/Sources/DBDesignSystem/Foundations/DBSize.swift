import SwiftUI

/// Component sizing tokens in points.
///
/// The number in a `size` token's name is its value. Add a token before using a new value.
///
/// ## Example
///
/// ```swift
/// Circle()
///     .frame(width: DBSize.size38, height: DBSize.size38)
/// ```
public enum DBSize {
    /// The width of a border or divider.
    public static let hairline: CGFloat = 1
    /// The width of the border that marks a selected item.
    public static let selectionBorder: CGFloat = 2
    public static let size8: CGFloat = 8
    public static let size16: CGFloat = 16
    public static let size20: CGFloat = 20
    public static let size24: CGFloat = 24
    public static let size30: CGFloat = 30
    public static let size38: CGFloat = 38
    public static let size40: CGFloat = 40
    /// The smallest comfortable size of an interactive element.
    public static let minimumTouchTarget: CGFloat = 44
    public static let size52: CGFloat = 52
    public static let size60: CGFloat = 60
    public static let size68: CGFloat = 68
    public static let size105: CGFloat = 105
    public static let size113: CGFloat = 113
    public static let size120: CGFloat = 120
    public static let size132: CGFloat = 132
    public static let size168: CGFloat = 168
    public static let size200: CGFloat = 200
    public static let size280: CGFloat = 280
    public static let size320: CGFloat = 320
}
