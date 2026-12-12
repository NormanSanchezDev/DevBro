//
//  DBPlaceholderModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 11/12/26.
//

/// Describes the text and optional illustration for a ``DBPlaceholder``.
///
/// ## Example
///
/// ```swift
/// let model = DBPlaceholderModel(
///     title: String(localized: "empty_title", bundle: .module),
///     description: String(localized: "empty_detail", bundle: .module),
///     image: .init(systemImage: "tray")
/// )
/// ```
public struct DBPlaceholderModel {
    /// The primary line, already localized by the caller when needed.
    public let title: String
    /// A second line that receives stronger visual emphasis.
    public let title2: String?
    /// Supporting text displayed after the titles.
    public let description: String?
    /// The optional image, including its accessibility label or action.
    public let image: DBImageModel?
    /// The position of the image relative to the text block.
    public let imagePlacement: DBPlaceholderImagePlacement
    /// Enables an animated gradient fill for the system image.
    public let animatesSystemImage: Bool

    /// Creates a placeholder with optional supporting content.
    ///
    /// - Parameters:
    ///   - title: The first line.
    ///   - title2: An optional emphasized second line.
    ///   - description: Optional supporting text.
    ///   - image: An optional image model.
    ///   - imagePlacement: The image position, above the text by default.
    ///   - animatesSystemImage: Uses a moving gradient for SF Symbols when
    ///     enabled. Reduce Motion keeps the gradient still. Defaults to false.
    public init(
        title: String,
        title2: String? = nil,
        description: String? = nil,
        image: DBImageModel? = nil,
        imagePlacement: DBPlaceholderImagePlacement = .top,
        animatesSystemImage: Bool = false
    ) {
        self.title = title
        self.title2 = title2
        self.description = description
        self.image = image
        self.imagePlacement = imagePlacement
        self.animatesSystemImage = animatesSystemImage
    }
}
