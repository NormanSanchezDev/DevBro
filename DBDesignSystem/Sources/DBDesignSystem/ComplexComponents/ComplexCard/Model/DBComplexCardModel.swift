//
//  DBComplexCardModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 13/12/26.
//

import SwiftUI

/// Configures the texts, symbol, buttons and background of a ``DBComplexCard``.
///
/// ## Example
///
/// ```swift
/// let model = DBComplexCardModel(
///     title: "main_title",
///     subtitle: "main_summary",
///     body: "main_detail",
///     systemImage: "sparkles",
///     actions: (primary: .init(title: "flow_continue", bundle: .module), secondary: nil, tertiary: nil),
///     backgroundStyle: .gradient,
///     bundle: .module
/// )
/// ```
public struct DBComplexCardModel {
    /// The localization key of the heading.
    public let title: StringLocalized
    /// The localization key of the line under the heading, if any.
    public let subtitle: NullableString
    /// The localization key of the description, if any.
    public let body: NullableString
    /// The SF Symbol shown in a badge above the heading, if any.
    public let systemImage: String?
    /// The buttons at the bottom of the card, if any.
    public let actions: DBButtonActions?
    /// The fill of the card, which also decides the text colors.
    public let backgroundStyle: DBBackgroundStyle
    /// The bundle that owns the text keys. `nil` uses the design system bundle.
    public let bundle: Bundle?
    /// Runs when the close button is pressed. `nil` hides the button.
    public let onClose: VoidClosure?
    /// An illustrated background that replaces ``backgroundStyle``, if any.
    public let artwork: DBCardArtwork?

    /// Creates the card configuration.
    ///
    /// - Parameters:
    ///   - title: The localization key of the heading.
    ///   - subtitle: The localization key of the line under the heading.
    ///   - body: The localization key of the description.
    ///   - systemImage: An SF Symbol shown in a badge above the heading.
    ///   - actions: The buttons of the card. Each button reads its own bundle.
    ///   - backgroundStyle: The fill of the card.
    ///   - bundle: The bundle that owns the text keys.
    ///   - onClose: Runs when the close button is pressed. Pass `nil` for a card
    ///     that cannot be closed.
    ///   - artwork: An illustrated background that replaces `backgroundStyle`.
    public init(
        title: StringLocalized,
        subtitle: NullableString = nil,
        body: NullableString = nil,
        systemImage: String? = nil,
        actions: DBButtonActions? = nil,
        backgroundStyle: DBBackgroundStyle = .surface,
        bundle: Bundle? = nil,
        onClose: VoidClosure? = nil,
        artwork: DBCardArtwork? = nil
    ) {
        self.artwork = artwork
        self.title = title
        self.subtitle = subtitle
        self.body = body
        self.systemImage = systemImage
        self.actions = actions
        self.backgroundStyle = backgroundStyle
        self.bundle = bundle
        self.onClose = onClose
    }
}
