//
//  DBChatRole.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 11/12/26.
//

import Foundation

/// Identifies the sender and determines the message bubble's appearance.
///
/// ## Example
///
/// ```swift
/// DBChatBubble(text: message, role: isMine ? .user : .assistant)
/// ```
public enum DBChatRole: Sendable, Equatable, Hashable {
    /// The person using the app. The bubble is filled and trailing.
    case user
    /// The assistant. The bubble uses the elevated surface and is leading.
    case assistant
}
