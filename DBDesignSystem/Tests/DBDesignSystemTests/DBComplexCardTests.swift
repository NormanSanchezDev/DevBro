//
//  DBComplexCardTests.swift
//  DBDesignSystemTests
//
//  Created by Norman Sánchez on 13/12/26.
//

import SwiftUI
import Testing
@testable import DBDesignSystem

@MainActor
@Test func complexCardRendersEveryStyleAndButtonCombination() throws {
    let button = DBButtonModel(title: "Go", bundle: .main)
    let combinations: [DBButtonActions?] = [
        nil,
        (primary: button, secondary: nil, tertiary: nil),
        (primary: button, secondary: button, tertiary: nil),
        (primary: button, secondary: button, tertiary: button)
    ]
    for style in DBBackgroundStyle.allCases {
        for actions in combinations {
            try render(DBComplexCard(model: .init(title: "Title", subtitle: "Subtitle", body: "Body",
                                                  systemImage: "sparkles", actions: actions,
                                                  backgroundStyle: style, bundle: .main, onClose: {})))
        }
    }
    try render(DBComplexCard(model: .init(title: "Title")))
    try render(DBComplexCard(model: .init(title: "Title", bundle: .main, onClose: {})) { _ in })
    try render(DBAnimatedGradient())
}

@Test func complexCardOnlyCanBeClosedWhenAskedTo() {
    #expect(DBComplexCardModel(title: "Title").onClose == nil)
}

@MainActor
private func render(_ view: some View) throws {
    let renderer = ImageRenderer(content: view.frame(width: 320, height: 568))
    #expect(try #require(renderer.cgImage).width == 320)
}
