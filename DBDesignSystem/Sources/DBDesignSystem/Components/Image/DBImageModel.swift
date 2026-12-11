//
//  DBImageModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 10/12/26.
//
//

import SwiftUI

/// A model to create an Image using [Image] from Swift UI Library
/// - Params:
///     - imageName: String vale with simple name.
public struct DBImageModel {
    public let imageName: String?
    public let imageResource: ImageResource?
    public let systemImage: String?
    public let url: URL?
    public let placeholder: Image?
    public let bundle: Bundle?
    public let action: (() -> Void)?
    /// A localized description of an informative image.
    public let accessibilityLabel: LocalizedStringKey?
    /// A localized name for the action, such as “Open profile”.
    public let accessibilityActionLabel: LocalizedStringKey?

    public init(
        imageName: String? = nil,
        imageResource: ImageResource? = nil,
        systemImage: String? = nil,
        url: URL? = nil,
        placeholder: Image? = nil,
        bundle: Bundle? = nil,
        action: (() -> Void)? = nil,
        accessibilityLabel: LocalizedStringKey? = nil,
        accessibilityActionLabel: LocalizedStringKey? = nil
    ) {
        self.imageName = imageName
        self.imageResource = imageResource
        self.systemImage = systemImage
        self.url = url
        self.placeholder = placeholder
        self.bundle = bundle
        self.action = action
        self.accessibilityLabel = accessibilityLabel
        self.accessibilityActionLabel = accessibilityActionLabel
    }
}
