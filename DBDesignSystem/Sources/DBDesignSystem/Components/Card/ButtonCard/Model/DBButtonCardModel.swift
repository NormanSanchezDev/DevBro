//
//  DBButtonCardModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI

/// Configures the localized content, appearance, and optional selection state of a button card.
///
/// ## Example
///
/// ```swift
/// let model = DBButtonCardModel(
///     title: "level_beginner",
///     subtitle: "level_beginner_detail",
///     checkState: .unchecked,
///     bundle: .module
/// )
/// ```
public struct DBButtonCardModel {
    let title: LocalizedStringKey
    let subtitle: LocalizedStringKey?
    let variant: DBButtonCardVariant
    /// The selection state. A nil value removes the indicator slot.
    public let checkState: DBCheckState?
    let bundle: Bundle?

    /// Creates a card label and configures its appearance.
    ///
    /// - Parameters:
    ///   - title: The localized primary label.
    ///   - subtitle: The localized supporting line. A nil value uses a compact, title-only layout.
    ///   - variant: The visual prominence of the card.
    ///   - checkState: An optional check. A disabled check also disables the button.
    ///   - bundle: The owning bundle for the strings. Defaults to the design system bundle.
    public init(
        title: LocalizedStringKey,
        subtitle: LocalizedStringKey? = nil,
        variant: DBButtonCardVariant = .standard,
        checkState: DBCheckState? = nil,
        bundle: Bundle? = nil
    ) {
        self.title = title
        self.subtitle = subtitle
        self.variant = variant
        self.checkState = checkState
        self.bundle = bundle
    }
}
