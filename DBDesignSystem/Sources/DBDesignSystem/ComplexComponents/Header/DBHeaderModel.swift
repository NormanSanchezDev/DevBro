//
//  HeaderModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI

/// Supplies a localized title and subtitle and an optional title color.
///
/// ## Example
///
/// ```swift
/// let header = DBHeaderModel(title: "main_title", subtitle: "main_summary", bundle: .module)
/// ```
public struct DBHeaderModel {
    let title: LocalizedStringKey
    let subtitle: LocalizedStringKey
    let color: Color?
    let bundle: Bundle

    /// Creates the header content.
    ///
    /// - Parameters:
    ///   - title: The localization key of the title.
    ///   - subtitle: The localization key of the supporting line.
    ///   - color: A color for the title. `nil` uses the primary text color.
    ///   - bundle: The bundle that owns both keys, usually the caller's `.module`.
    public init(title: LocalizedStringKey, subtitle: LocalizedStringKey, color: Color? = nil, bundle: Bundle) {
        self.title = title
        self.subtitle = subtitle
        self.color = color
        self.bundle = bundle
    }
}
