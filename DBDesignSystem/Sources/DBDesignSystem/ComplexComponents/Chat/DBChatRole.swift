//
//  DBChatRole.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 11/12/26.
//

import Foundation

/// Identifies the sender and determines the message bubble's appearance.
public enum DBChatRole: Sendable, Equatable, Hashable {
    case user
    case assistant
}
