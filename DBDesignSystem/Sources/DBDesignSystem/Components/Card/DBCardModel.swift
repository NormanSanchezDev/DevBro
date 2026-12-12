//
//  CardViewModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 10/12/26.
//

import SwiftUI

/// Supplies a card's text and optional background treatment.
///
/// ## Example
///
/// ```swift
/// let model = DBCardModel(
///     title: .init("card_title", type: .title, bundle: .module),
///     subtitle: .init("card_subtitle", type: .headline, bundle: .module),
///     backgroundGradient: Gradient(colors: [.clear, DBColor.Violet.glow])
/// )
/// ```
public struct DBCardModel {
    /// The first line of the card.
    public let title: DBTextModel
    /// The line below the title.
    public let subtitle: DBTextModel?
    /// The supporting text at the end of the card.
    public let description: DBTextModel?
    /// An image that fills the card behind the text.
    public let imageBackground: Image?
    /// A gradient drawn from the top-leading corner, over the image.
    public let backgroundGradient: Gradient?


    /// Creates the card content.
    ///
    /// - Parameters:
    ///   - title: The first line.
    ///   - subtitle: An optional second line.
    ///   - description: Optional supporting text.
    ///   - imageBackground: An optional background image.
    ///   - backgroundGradient: An optional gradient over the background.
    public init(
        title: DBTextModel,
        subtitle: DBTextModel? = nil,
        description: DBTextModel? = nil,
        imageBackground: Image? = nil,
        backgroundGradient: Gradient? = nil
    ) {
        self.title = title
        self.subtitle = subtitle
        self.description = description
        self.imageBackground = imageBackground
        self.backgroundGradient = backgroundGradient
    }

}
