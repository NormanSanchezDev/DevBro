//
//  DBButtonCardVariant.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 11/12/26.
//

/// Controls the visual prominence of a button card independently of selection.
///
/// ## Example
///
/// ```swift
/// DBButtonCardModel(title: "level_beginner", variant: .prominent, bundle: .module)
/// ```
public enum DBButtonCardVariant: Equatable, Sendable {
    /// A faint brand gradient behind themed text.
    case standard
    /// A strong brand gradient behind light text.
    case prominent
}
