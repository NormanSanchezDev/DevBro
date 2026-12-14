//
//  DBCalloutTests.swift
//  DBDesignSystemTests
//
//  Created by Norman Sánchez on 14/12/26.
//

import SwiftUI
import Testing
@testable import DBDesignSystem

@Test func everyCalloutTypeHasItsOwnSymbol() {
    let symbols = Set(DBCalloutType.allCases.map(\.systemImage))

    #expect(symbols.count == DBCalloutType.allCases.count)
}

@MainActor
@Test(arguments: DBCalloutType.allCases)
func calloutDescriptionAddsHeight(type: DBCalloutType) throws {
    func height(description: DBTextModel?) throws -> CGFloat {
        let callout = DBCallout(model: .init(title: .init("Title"), description: description, type: type))
            .frame(width: 320)
        return try #require(ImageRenderer(content: callout).cgImage).size.height
    }

    #expect(try height(description: .init("Description")) > height(description: nil))
}
