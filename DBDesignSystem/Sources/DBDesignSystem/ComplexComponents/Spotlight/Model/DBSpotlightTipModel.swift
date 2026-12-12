//
//  DBSpotlightTipModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI

/// Configures the localized texts of a spotlight tip.
///
/// ## Example
///
/// ```swift
/// let model = DBSpotlightTipModel(
///     title: "tip_title",
///     description: "tip_description",
///     buttonTitle: "flow_continue",
///     bundle: .module
/// )
/// ```
public struct DBSpotlightTipModel {
    let title: LocalizedStringKey
    let description: LocalizedStringKey
    let buttonTitle: LocalizedStringKey
    let bundle: Bundle?

    /// Creates the content of a tip.
    ///
    /// - Parameters:
    ///   - title: The localized heading.
    ///   - description: The localized explanation of the highlighted element.
    ///   - buttonTitle: The localized label of the button that dismisses the tip.
    ///   - bundle: The bundle that owns the keys. `nil` uses the design system bundle.
    public init(
        title: LocalizedStringKey,
        description: LocalizedStringKey,
        buttonTitle: LocalizedStringKey,
        bundle: Bundle? = nil
    ) {
        self.title = title
        self.description = description
        self.buttonTitle = buttonTitle
        self.bundle = bundle
    }
}
