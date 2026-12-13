//
//  DBChildViewTests.swift
//  DBDesignSystemTests
//
//  Created by Norman Sánchez on 13/12/26.
//

import SwiftUI
import Testing
@testable import DBDesignSystem

@MainActor
@Test func childViewRendersWithAndWithoutActions() throws {
    let header = DBHeaderModel(title: "Title", subtitle: "Subtitle", bundle: .main)
    try render(DBChildView(header: header) { Text(verbatim: "content") })
    try render(DBChildView { Text(verbatim: "content") } actions: { Button("Go") {} })
    try render(ChildViewWithSingleButton())
    try render(ChildViewWithTwoButtons())
    try render(ChildViewWithThreeButtons())
}

@MainActor
@Test func chatComposerRendersEveryState() throws {
    let model = DBChatComposerModel(placeholder: "Ask", sendLabel: "Send", bundle: .main)
    for (text, sending) in [("", false), ("Hello", false), ("Hello", true)] {
        try render(DBChatComposer(model: model, text: .constant(text), isSending: sending) {})
    }
}

@MainActor
private func render(_ view: some View) throws {
    let renderer = ImageRenderer(content: view.frame(width: 320, height: 568))
    #expect(try #require(renderer.cgImage).width == 320)
}
