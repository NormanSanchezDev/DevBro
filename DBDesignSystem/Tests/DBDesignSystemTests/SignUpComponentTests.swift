//
//  SignUpComponentTests.swift
//  DBDesignSystemTests
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI
import Testing
@testable import DBDesignSystem

@MainActor
private func render(_ view: some View, scheme: ColorScheme) throws -> CGImage {
    try #require(ImageRenderer(content: view
        .environment(\.colorScheme, scheme)
        .frame(width: 320)).cgImage)
}

@MainActor
@Test(arguments: [ColorScheme.light, ColorScheme.dark])
func anInvalidFieldAddsItsMessageUnderTheBox(scheme: ColorScheme) throws {
    let valid = DBInputModel(title: "Email", kind: .email)
    let invalid = valid.showing(error: "The @ is missing.")
    let plain = try render(DBInput(model: valid, value: .constant("dev")), scheme: scheme)
    let marked = try render(DBInput(model: invalid, value: .constant("dev")), scheme: scheme)
    #expect(marked.size.height > plain.size.height)
    #expect(invalid.showing(error: nil).errorMessage == nil)
}

@MainActor
@Test(arguments: [ColorScheme.light, ColorScheme.dark])
func aRequirementLooksDifferentOnceMet(scheme: ColorScheme) throws {
    func list(isMet: Bool) -> DBRequirementList {
        DBRequirementList(model: .init(items: [.init(id: "number", title: "1 number", isMet: isMet)], bundle: .main))
    }
    let pending = try render(list(isMet: false), scheme: scheme)
    let met = try render(list(isMet: true), scheme: scheme)
    #expect(try pending.pngData() != met.pngData())
}

@MainActor
@Test(arguments: [ColorScheme.light, ColorScheme.dark])
func theGoogleButtonKeepsItsHeightAndFullWidth(scheme: ColorScheme) throws {
    let button = DBGoogleButton(model: .init(title: "Continue with Google", bundle: .main)) {}
    let image = try render(button, scheme: scheme)
    #expect(image.size == CGSize(width: 320, height: DBSize.size52))
}
