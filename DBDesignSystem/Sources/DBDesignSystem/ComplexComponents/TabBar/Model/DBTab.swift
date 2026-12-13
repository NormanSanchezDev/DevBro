//
//  DBTab.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 13/12/26.
//

import SwiftUI

/// A destination of a ``DBTabBar``.
///
/// ## Example
///
/// ```swift
/// let home = DBTab(id: "home", "tab_home", icon: "house")
/// ```
public struct DBTab: Identifiable {
    /// The stable value that the tab bar selects. Unique within a tab bar.
    public let id: String
    /// The localized title under the icon, read from the model's bundle.
    public let title: LocalizedStringKey
    /// The SF Symbol of the tab.
    public let icon: String

    /// Creates a tab.
    ///
    /// - Parameters:
    ///   - id: The stable value that the tab bar selects.
    ///   - title: The localized title of the tab.
    ///   - icon: The name of an SF Symbol.
    public init(id: String, _ title: LocalizedStringKey, icon: String) {
        self.id = id
        self.title = title
        self.icon = icon
    }
}
