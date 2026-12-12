//
//  DBChatBubbleAction.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI

/// Defines an identified action, its label, and the handler for a chat bubble button.
///
/// ## Example
///
/// ```swift
/// let copy = DBChatBubbleAction(id: "code", title: "Show code", systemImage: "curlybraces") {
///     viewModel.showCode()
/// }
/// ```
public struct DBChatBubbleAction: Identifiable {
    /// Distinguishes the actions of one bubble.
    public let id: String
    /// The button label, already localized.
    public let title: String
    /// The SF Symbol of the button.
    public let systemImage: String
    /// Runs when the button is pressed.
    public let handler: () -> Void

    /// Creates an action.
    ///
    /// - Parameters:
    ///   - id: A value unique within the bubble.
    ///   - title: The localized label.
    ///   - systemImage: An SF Symbol name.
    ///   - handler: Runs when the button is pressed.
    public init(
        id: String,
        title: String,
        systemImage: String,
        handler: @escaping () -> Void
    ) {
        self.id = id
        self.title = title
        self.systemImage = systemImage
        self.handler = handler
    }
}
