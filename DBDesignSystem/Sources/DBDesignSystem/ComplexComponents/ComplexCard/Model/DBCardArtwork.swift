//
//  DBCardArtwork.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 14/12/26.
//

/// A background that alludes to a topic: a color gradient with large SF Symbols.
///
/// ## Example
///
/// ```swift
/// let model = DBComplexCardModel(
///     title: "main_title",
///     bundle: .module,
///     artwork: .init(tint: .blue, symbols: ["cylinder.split.1x2", "shippingbox"])
/// )
/// ```
public struct DBCardArtwork: Hashable, Sendable {
    /// The colors of the gradient.
    public let tint: DBArtworkTint
    /// The SF Symbols drawn over it. Up to three are shown.
    public let symbols: [String]

    /// Creates an artwork.
    ///
    /// - Parameters:
    ///   - tint: The colors of the gradient.
    ///   - symbols: The SF Symbols drawn over it.
    public init(tint: DBArtworkTint, symbols: [String]) {
        self.tint = tint
        self.symbols = symbols
    }
}
