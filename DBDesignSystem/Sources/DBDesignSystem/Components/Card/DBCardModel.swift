//
//  CardViewModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 10/12/26.
//

import SwiftUI

/// Supplies a card's text and optional background treatment.
public struct DBCardModel {
    public let title: DBTextModel
    public let subtitle: DBTextModel?
    public let description: DBTextModel?
    public let imageBackground: Image?
    public let backgroundGradient: Gradient?
    
    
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
