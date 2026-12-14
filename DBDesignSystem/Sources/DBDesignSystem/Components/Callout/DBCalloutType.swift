//
//  DBCalloutType.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 14/12/26.
//

import SwiftUI

/// The intent of a ``DBCallout``, which selects its symbol and tint.
///
/// ## Example
///
/// ```swift
/// let model = DBCalloutModel(title: .init("tip_title", bundle: .module), type: .tip)
/// ```
public enum DBCalloutType: CaseIterable, Identifiable, Sendable {
    /// Neutral information.
    case info
    /// Something to be careful with.
    case warning
    /// A mistake and why it happens.
    case bug
    /// The main points of what was explained.
    case summary
    /// Something that went well.
    case success
    /// A remark about code.
    case code
    /// A concrete case.
    case example
    /// An idea or comparison that makes a concept easier.
    case tip
    /// A longer explanation.
    case explanation

    /// The case itself, so the types can be listed.
    public var id: Self { self }

    var systemImage: String {
        switch self {
        case .info: "info.circle.fill"
        case .warning: "exclamationmark.triangle.fill"
        case .bug: "ladybug.fill"
        case .summary: "list.bullet.clipboard.fill"
        case .success: "checkmark.circle.fill"
        case .code: "chevron.left.forwardslash.chevron.right"
        case .example: "doc.text.fill"
        case .tip: "lightbulb.fill"
        case .explanation: "text.bubble.fill"
        }
    }

    func tint(in theme: DBTheme) -> Color {
        switch self {
        case .info, .tip, .explanation: theme.colors.accent
        case .summary, .code, .example: theme.colors.secondary
        case .success: theme.colors.successText
        case .warning: theme.colors.warningText
        case .bug: theme.colors.error
        }
    }
}
