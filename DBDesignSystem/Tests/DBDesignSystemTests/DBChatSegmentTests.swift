//
//  DBChatSegmentTests.swift
//  DBDesignSystemTests
//
//  Created by Norman Sánchez on 13/12/26.
//

import SwiftUI
import Testing
@testable import DBDesignSystem

@Test func messagesSplitAtCodeFences() {
    let message = "Example:\n```swift\nactor A {\n    var x = 0\n}\n```\nDone."
    #expect(DBChatSegment.segments(of: message) == [
        .prose("Example:"), .code("actor A {\n    var x = 0\n}"), .prose("Done.")
    ])
    #expect(DBChatSegment.segments(of: "plain `code`") == [.prose("plain `code`")])
    #expect(DBChatSegment.segments(of: "```\nunclosed") == [.code("unclosed")])
    #expect(DBChatSegment.segments(of: "```\n```").isEmpty)
}

@MainActor
@Test func bubbleWithCodeRenders() throws {
    let bubble = DBChatBubble(text: "Look:\n```swift\nlet x = 1\n```", role: .assistant)
    let renderer = ImageRenderer(content: bubble.frame(width: 320, height: 400))
    #expect(try #require(renderer.cgImage).width == 320)
}
