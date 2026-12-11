//
//  DBChatBubbleAction.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI

/// Defines an identified action, its label, and the handler for a chat bubble button.
public struct DBChatBubbleAction: Identifiable {
    public let id: String
    public let title: String
    public let systemImage: String
    public let handler: () -> Void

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
