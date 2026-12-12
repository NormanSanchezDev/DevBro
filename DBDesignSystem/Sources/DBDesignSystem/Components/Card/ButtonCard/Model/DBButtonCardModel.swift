//
//  DBButtonCardModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI

/// Configures the localized content and appearance of a button card.
///
/// ## Example
///
/// ```swift
/// let model = DBButtonCardModel(
///     title: "level_beginner",
///     subtitle: "level_beginner_detail",
///     bundle: .module
/// )
/// ```
public struct DBButtonCardModel {
    let title: LocalizedStringKey
    let subtitle: LocalizedStringKey?
    let variant: DBButtonCardVariant
    let bundle: Bundle?

    /// Creates a card label and configures its appearance.
    ///
    /// - Parameters:
    ///   - title: The localized primary label.
    ///   - subtitle: The localized supporting line. A nil value uses a compact, title-only layout.
    ///   - variant: The visual prominence of the card.
    ///   - bundle: The owning bundle for the strings. Defaults to the design system bundle.
    public init(
        title: LocalizedStringKey,
        subtitle: LocalizedStringKey? = nil,
        variant: DBButtonCardVariant = .standard,
        bundle: Bundle? = nil
    ) {
        self.title = title
        self.subtitle = subtitle
        self.variant = variant
        self.bundle = bundle
    }
}
