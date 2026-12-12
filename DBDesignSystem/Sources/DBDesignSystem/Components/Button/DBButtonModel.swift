//
//  DBButtonModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 10/12/26.
//

import SwiftUI

/// Configures the localized label, optional SF Symbol, and appearance of a button.
///
/// ## Example
///
/// ```swift
/// let model = DBButtonModel(
///     title: "flow_continue",
///     type: .primary,
///     systemImage: "arrow.right",
///     bundle: .module
/// )
/// ```
public struct DBButtonModel {
    /// The localization key of the label.
    public let title: LocalizedStringKey
    /// The visual prominence and availability.
    public let type: DBButtonType
    /// The SF Symbol shown before the title, if any.
    public let systemImage: String?
    /// The bundle that owns ``title``. `nil` uses the design system bundle.
    public let bundle: Bundle?

    /// Creates the button configuration.
    ///
    /// - Parameters:
    ///   - title: The localization key of the label.
    ///   - type: The visual prominence of the button.
    ///   - systemImage: An SF Symbol shown before the title.
    ///   - bundle: The bundle that owns the key.
    public init(
        title: LocalizedStringKey,
        type: DBButtonType = .primary,
        systemImage: String? = nil,
        bundle: Bundle? = nil
    ) {
        self.title = title
        self.type = type
        self.systemImage = systemImage
        self.bundle = bundle
    }
}
