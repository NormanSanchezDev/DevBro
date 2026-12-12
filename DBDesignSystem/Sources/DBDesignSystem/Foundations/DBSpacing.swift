//
//  DBSpacing.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 10/12/26.
//

import SwiftUI

/// The spacing scale from Figma, expressed in SwiftUI points.
///
/// Every padding and stack spacing comes from here. Add a step before using a new value.
/// The number in a `space` token's name is its value. Prefer the aliases ``small``,
/// ``medium``, ``large`` and ``extraLarge`` for layout between blocks.
///
/// ## Example
///
/// ```swift
/// VStack(spacing: DBSpacing.space8) {
///     Text("Title")
///     Text("Subtitle")
/// }
/// .padding(DBSpacing.medium)
/// ```
public enum DBSpacing {
    /// No spacing.
    public static let none: CGFloat = 0
    public static let space4: CGFloat = 4
    public static let space5: CGFloat = 5
    public static let space8: CGFloat = 8
    public static let space10: CGFloat = 10
    public static let space12: CGFloat = 12
    public static let space16: CGFloat = 16
    public static let space18: CGFloat = 18
    public static let space19: CGFloat = 19
    public static let space20: CGFloat = 20
    public static let space22: CGFloat = 22
    public static let space24: CGFloat = 24
    public static let space27: CGFloat = 27
    public static let space28: CGFloat = 28
    public static let space30: CGFloat = 30
    public static let space32: CGFloat = 32
    public static let space44: CGFloat = 44
    public static let space48: CGFloat = 48
    public static let space64: CGFloat = 64
    public static let space72: CGFloat = 72

    /// Separates related blocks. 16 points.
    public static let small = space16
    /// The page margin. 24 points.
    public static let medium = space24
    /// Separates sections. 32 points.
    public static let large = space32
    /// The widest separation. 48 points.
    public static let extraLarge = space48
}
