//
//  DBAnswerOptionCardTests.swift
//  DBDesignSystemTests
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI
import Testing
@testable import DBDesignSystem

@MainActor
@Test func answerOptionLooksDifferentWhenSelected() throws {
    func render(_ isSelected: Bool) throws -> CGImage {
        let card = DBAnswerOptionCard(model: .init(letter: "A", title: .init("Respuesta"), isSelected: isSelected) {})
            .frame(width: 320, height: 80)
        return try #require(ImageRenderer(content: card).cgImage)
    }

    let plain = try render(false)
    let selected = try render(true)
    #expect(plain.width == selected.width)
    #expect(try plain.pngData() != selected.pngData())
}
