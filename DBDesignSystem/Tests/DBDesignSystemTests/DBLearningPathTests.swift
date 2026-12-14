//
//  DBLearningPathTests.swift
//  DBDesignSystemTests
//
//  Created by Norman Sánchez on 14/12/26.
//

import SwiftUI
import Testing
@testable import DBDesignSystem

@MainActor
@Test func learningPathRendersEveryStateAndTint() throws {
    let nodes = DBLearningPathNode.State.allCases.enumerated().map { index, state in
        DBLearningPathNode(id: "\(index)", title: "Level \(index)", state: state)
    }
    for tint in DBArtworkTint.allCases {
        try render(DBLearningPath(model: .init(nodes: nodes, tint: tint, onSelect: { _ in })))
    }
    _ = DBLearningPathConnector(start: 0, end: DBSize.size68)
        .path(in: .init(x: 0, y: 0, width: 200, height: 44))
}

@MainActor
@Test func learningPathZigzagsAndRepeats() {
    let offsets = (0..<5).map { DBLearningPath.offset(at: $0) }
    #expect(offsets == [0, DBSize.size68, 0, -DBSize.size68, 0])
}

@MainActor
@Test func artworkCardRendersWithAndWithoutAction() throws {
    for tint in DBArtworkTint.allCases {
        let model = DBComplexCardModel(
            title: "Title", bundle: .main, artwork: .init(tint: tint, symbols: ["brain", "sparkles", "function"])
        )
        try render(DBComplexCard(model: model))
        try render(DBComplexCard(model: model) { _ in })
    }
}

@Test func artworkColorsKeepWhiteTextReadable() {
    for tint in DBArtworkTint.allCases {
        for value in [tint.values.top, tint.values.bottom] {
            let channels = [16, 8, 0].map { shift -> Double in
                let channel = Double((value >> shift) & 0xFF) / 255
                return channel <= 0.04045 ? channel / 12.92 : pow((channel + 0.055) / 1.055, 2.4)
            }
            let luminance = 0.2126 * channels[0] + 0.7152 * channels[1] + 0.0722 * channels[2]
            #expect(1.05 / (luminance + 0.05) >= 4.5, "\(tint)")
        }
    }
}

@MainActor
private func render(_ view: some View) throws {
    let renderer = ImageRenderer(content: view.frame(width: 320, height: 568))
    #expect(try #require(renderer.cgImage).width == 320)
}
