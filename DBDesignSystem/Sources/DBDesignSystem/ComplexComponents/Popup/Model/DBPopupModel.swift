//
//  DBPopupModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI

/// Configures the localized texts of a popup with one or two actions.
///
/// With the mascot, the texts appear inside a speech bubble under the DevBro bird.
///
/// ## Example
///
/// ```swift
/// let model = DBPopupModel(
///     title: "popup_title",
///     message: "popup_message",
///     confirmTitle: "flow_continue",
///     cancelTitle: "flow_cancel",
///     bundle: .module
/// )
/// ```
public struct DBPopupModel {
    let title: LocalizedStringKey
    let message: LocalizedStringKey
    let confirmTitle: LocalizedStringKey
    let cancelTitle: LocalizedStringKey?
    let showsMascot: Bool
    let bundle: Bundle?

    /// Creates the content of a popup.
    ///
    /// - Parameters:
    ///   - title: The localized heading.
    ///   - message: The localized text under the heading.
    ///   - confirmTitle: The localized label of the main action.
    ///   - cancelTitle: The localized label of the action that gives up. `nil` shows only the main action.
    ///   - bundle: The bundle that owns the keys. `nil` uses the design system bundle.
    ///   - showsMascot: Presents the title and message as something the DevBro mascot says.
    public init(
        title: LocalizedStringKey,
        message: LocalizedStringKey,
        confirmTitle: LocalizedStringKey,
        cancelTitle: LocalizedStringKey? = nil,
        bundle: Bundle? = nil,
        showsMascot: Bool = false
    ) {
        self.title = title
        self.message = message
        self.confirmTitle = confirmTitle
        self.cancelTitle = cancelTitle
        self.bundle = bundle
        self.showsMascot = showsMascot
    }
}
