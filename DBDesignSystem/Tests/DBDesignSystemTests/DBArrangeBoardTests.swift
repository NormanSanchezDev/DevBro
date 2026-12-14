//
//  DBArrangeBoardTests.swift
//  DBDesignSystemTests
//
//  Created by Norman Sánchez on 14/12/26.
//

import SwiftUI
import Testing
@testable import DBDesignSystem

private final class BoardLog {
    var placed: [[String]] = []
    var removed: [String] = []
    var selected: [String] = []

    func model(selectedID: String?) -> DBArrangeBoardModel {
        DBArrangeBoardModel(
            slots: [
                .init(id: "filled", label: "Filled", blockID: "a", text: "a()", outcome: .correct),
                .init(id: "wrong", label: "Wrong", blockID: "c", text: "c()", outcome: .incorrect),
                .init(id: "empty", label: "Empty")
            ],
            blocks: [.init(id: "b", text: "b()")],
            selectedID: selectedID,
            onSelect: { self.selected.append($0) },
            onPlace: { self.placed.append([$0, $1]) },
            onRemove: { self.removed.append($0) }
        )
    }
}

@Test func tappingASlotPlacesTheSelectedBlockOrEmptiesIt() {
    let log = BoardLog()
    let idle = log.model(selectedID: nil)
    idle.tap(idle.slots[2])
    idle.tap(idle.slots[0])
    #expect(log.placed.isEmpty && log.removed == ["filled"])

    let selecting = log.model(selectedID: "b")
    selecting.tap(selecting.slots[2])
    #expect(log.placed == [["b", "empty"]])
}

@Test func droppingAcceptsOnlyBlocksOfTheBoard() {
    let log = BoardLog()
    let model = log.model(selectedID: nil)
    #expect(model.drop(["b"], on: model.slots[2]))
    #expect(model.drop(["a"], on: model.slots[2]))
    #expect(!model.drop(["elsewhere"], on: model.slots[2]))
    #expect(!model.drop([], on: model.slots[2]))
    #expect(log.placed == [["b", "empty"], ["a", "empty"]])
}

@MainActor
@Test func boardChipAndCorrectedAnswersRender() throws {
    let log = BoardLog()
    for selected in [nil, "b"] {
        try render(DBArrangeBoard(model: log.model(selectedID: selected)))
    }
    try render(DBChip(model: .init(title: "Course", systemImage: "book")))
    try render(DBChip(model: .init(title: "Course")))
    for outcome in [DBAnswerOutcome.correct, .incorrect] {
        try render(DBAnswerOptionCard(model: .init(
            letter: "A", title: .init("Answer"), isSelected: true, outcome: outcome
        ) {}))
    }
}

@MainActor
@Test func codeMarksTheRunningLine() throws {
    let code = "for (let i = 0; i < 2; i++) {\n  jump();\n}"
    let line = try #require(DBCodeVisualizer.range(ofLine: 2, in: code))
    #expect(code[line] == "  jump();")
    #expect(DBCodeVisualizer.range(ofLine: 4, in: code) == nil)
    #expect(DBCodeVisualizer.range(ofLine: 0, in: code) == nil)
    try render(DBCodeVisualizer(code: code, highlightedLine: 2))
}

@MainActor
private func render(_ view: some View) throws {
    let renderer = ImageRenderer(content: view.frame(width: 320, height: 568))
    #expect(try #require(renderer.cgImage).width == 320)
}
