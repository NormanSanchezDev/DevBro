//
//  DBButtonModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 10/12/26.
//

import SwiftUI

/// Configures the localized label, optional SF Symbol, and appearance of a button.
public struct DBButtonModel {
    public let title: LocalizedStringKey
    public let type: DBButtonType
    public let systemImage: String?
    public let bundle: Bundle?

    public init(
        title: LocalizedStringKey,
        type: DBButtonType = .primary,
        systemImage: String? = nil,
        bundle: Bundle? = nil
    ) {
        self.title = title
        self.type = type
        self.systemImage = systemImage
        self.bundle = bundle
    }
}
