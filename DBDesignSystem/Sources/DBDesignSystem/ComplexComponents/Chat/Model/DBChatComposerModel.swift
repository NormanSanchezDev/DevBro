//
//  DBChatComposerModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 13/12/26.
//

import SwiftUI

/// Configures the localized texts of a ``DBChatComposer``.
///
/// ## Example
///
/// ```swift
/// let model = DBChatComposerModel(
///     placeholder: "chat_placeholder",
///     sendLabel: "chat_send",
///     bundle: .module
/// )
/// ```
public struct DBChatComposerModel {
    let placeholder: LocalizedStringKey
    let sendLabel: LocalizedStringKey
    let bundle: Bundle

    /// Creates the content of a composer.
    ///
    /// - Parameters:
    ///   - placeholder: The localization key shown while the field is empty.
    ///   - sendLabel: The localization key that assistive technologies read for the send button.
    ///   - bundle: The bundle that owns both keys, usually the caller's `.module`.
    public init(placeholder: LocalizedStringKey, sendLabel: LocalizedStringKey, bundle: Bundle) {
        self.placeholder = placeholder
        self.sendLabel = sendLabel
        self.bundle = bundle
    }
}
