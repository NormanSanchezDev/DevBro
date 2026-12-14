//
//  DBChipModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 14/12/26.
//

import SwiftUI

/// The label of a ``DBChip``.
///
/// ## Example
///
/// ```swift
/// let model = DBChipModel(title: "school_name", systemImage: "book", bundle: .module)
/// ```
public struct DBChipModel {
    let title: LocalizedStringKey
    let systemImage: String?
    let bundle: Bundle?

    /// Creates the content of a chip.
    ///
    /// - Parameters:
    ///   - title: The localization key of the label.
    ///   - systemImage: An SF Symbol shown before the label.
    ///   - bundle: The bundle that owns the key. `nil` uses the design system bundle.
    public init(title: LocalizedStringKey, systemImage: String? = nil, bundle: Bundle? = nil) {
        self.title = title
        self.systemImage = systemImage
        self.bundle = bundle
    }
}
