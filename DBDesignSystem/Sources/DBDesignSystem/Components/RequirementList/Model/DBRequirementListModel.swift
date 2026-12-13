//
//  DBRequirementListModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI

/// Configures the rules of a ``DBRequirementList``.
///
/// ## Example
///
/// ```swift
/// let model = DBRequirementListModel(
///     items: [.init(id: "number", title: "password_rule_number", isMet: false)],
///     bundle: .module
/// )
/// ```
public struct DBRequirementListModel {
    /// One rule of the list.
    public struct Item: Identifiable {
        /// A stable identifier of the rule.
        public let id: String
        let title: LocalizedStringKey
        let isMet: Bool

        /// Creates a rule.
        ///
        /// - Parameters:
        ///   - id: A stable identifier of the rule.
        ///   - title: The localization key that describes the rule.
        ///   - isMet: Whether the current value satisfies it.
        public init(id: String, title: LocalizedStringKey, isMet: Bool) {
            self.id = id
            self.title = title
            self.isMet = isMet
        }
    }

    let items: [Item]
    let bundle: Bundle?

    /// Creates the list configuration.
    ///
    /// - Parameters:
    ///   - items: The rules, in the order they are shown.
    ///   - bundle: The bundle that owns the titles. `nil` uses the design system bundle.
    public init(items: [Item], bundle: Bundle? = nil) {
        self.items = items
        self.bundle = bundle
    }
}
