import SwiftUI
import Testing
@testable import DBDesignSystem

@MainActor
private func image(_ view: some View) throws -> CGImage {
    let renderer = ImageRenderer(content: view.frame(width: 320, height: 200))
    return try #require(renderer.cgImage)
}

@MainActor
@Test func scoreCardClampsAndDrawsItsValue() throws {
    #expect(DBScoreCardModel(score: 130, caption: "Score").score == 100)
    #expect(DBScoreCardModel(score: -5, caption: "Score").score == 0)
    let low = try image(DBScoreCard(model: .init(score: 10, caption: "Score")))
    let high = try image(DBScoreCard(model: .init(score: 90, caption: "Score")))
    #expect(try low.pngData() != high.pngData())
}

@MainActor
@Test func insightListDrawsOnlyWhenItHasRows() throws {
    func list(_ items: [LocalizedStringKey]) -> DBInsightList {
        DBInsightList(model: .init(title: "Strengths", systemImage: "checkmark.circle", items: items))
    }
    let empty = try image(list([]))
    let blank = try image(Color.clear)
    let filled = try image(list(["Testing"]))
    #expect(try empty.pngData() == blank.pngData())
    #expect(try filled.pngData() != empty.pngData())
}
