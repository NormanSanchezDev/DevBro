//
//  DBBackgroundStyle.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 13/12/26.
//

/// Selects the fill drawn behind a view.
///
/// ## Example
///
/// ```swift
/// Text(verbatim: "DevBro")
///     .dbBackgroundStyle(.plane)
/// ```
public enum DBBackgroundStyle: CaseIterable, Sendable {
    /// The neutral card surface, for text in the theme's text colors.
    case surface
    /// A solid brand fill, for text drawn over ``DBColor/primary``.
    case plane
    /// The animated violet mesh of ``DBAnimatedGradient``, for light text.
    case gradient
}
