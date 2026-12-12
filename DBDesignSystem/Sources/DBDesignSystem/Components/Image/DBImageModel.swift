//
//  DBImageModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 10/12/26.
//
//

import SwiftUI

/// Supplies an image source, a fallback, and optional accessibility and action metadata.
///
/// Set one source. If there are several, ``DBImage`` uses the first of ``url``,
/// ``imageResource``, ``imageName`` and ``systemImage``.
///
/// ## Example
///
/// ```swift
/// let bird = DBImageModel(imageName: "devbro_bird")
/// let symbol = DBImageModel(systemImage: "swift")
/// let remote = DBImageModel(
///     url: avatarURL,
///     placeholder: Image(systemName: "person.crop.circle")
/// )
/// ```
public struct DBImageModel {
    /// The name of an asset in ``bundle``.
    public let imageName: String?
    /// A generated asset resource.
    public let imageResource: ImageResource?
    /// The name of an SF Symbol.
    public let systemImage: String?
    /// The address of a remote image.
    public let url: URL?
    /// Shown when there is no source or a download fails. Defaults to the `photo` symbol.
    public let placeholder: Image?
    /// The bundle that owns the asset and labels. `nil` uses the design system bundle.
    public let bundle: Bundle?
    /// When set, the image becomes a button.
    public let action: (() -> Void)?
    /// A localized description of an informative image.
    public let accessibilityLabel: LocalizedStringKey?
    /// A localized name for the action, such as “Open profile”.
    public let accessibilityActionLabel: LocalizedStringKey?

    /// Creates the image description.
    ///
    /// - Parameters:
    ///   - imageName: An asset name.
    ///   - imageResource: A generated asset resource.
    ///   - systemImage: An SF Symbol name.
    ///   - url: A remote address.
    ///   - placeholder: The fallback image.
    ///   - bundle: The bundle that owns the asset and labels.
    ///   - action: Makes the image a button.
    ///   - accessibilityLabel: Describes an informative image.
    ///   - accessibilityActionLabel: Names the action for assistive technologies.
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
