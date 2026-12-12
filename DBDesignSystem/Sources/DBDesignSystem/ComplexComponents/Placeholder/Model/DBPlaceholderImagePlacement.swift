/// Places a placeholder's image above or below its text.
///
/// ## Example
///
/// ```swift
/// DBPlaceholderModel(title: "Powered by", image: .init(systemImage: "swift"), imagePlacement: .bottom)
/// ```
public enum DBPlaceholderImagePlacement: Equatable, Sendable {
    /// Displays the image first.
    case top
    /// Displays the image after both titles and the optional description.
    case bottom
}
