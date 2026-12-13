//
//  DBTabBarModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 13/12/26.
//

import SwiftUI

/// Describes the tabs shown by a ``DBTabBar``.
///
/// ## Example
///
/// ```swift
/// let model = DBTabBarModel(
///     tabs: [
///         DBTab(id: "home", "tab_home", icon: "house"),
///         DBTab(id: "profile", "tab_profile", icon: "person")
///     ],
///     bundle: .module
/// )
/// ```
public struct DBTabBarModel {
    /// The tabs that are not part of a section, in display order.
    public let tabs: [DBTab]
    /// The titled groups that follow ``tabs``.
    public let sections: [DBSectionTab]
    /// The bundle that owns every title.
    public let bundle: Bundle

    /// Creates the content of a tab bar.
    ///
    /// - Parameters:
    ///   - tabs: The tabs outside any section.
    ///   - sections: The titled groups of tabs.
    ///   - bundle: The bundle of the module that owns the titles, usually the caller's `.module`.
    public init(tabs: [DBTab], sections: [DBSectionTab] = [], bundle: Bundle) {
        self.tabs = tabs
        self.sections = sections
        self.bundle = bundle
    }
}
