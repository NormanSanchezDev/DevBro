//
//  DBPopupTests.swift
//  DBDesignSystemTests
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI
import Testing
@testable import DBDesignSystem

@MainActor
@Test func popupCoversTheScreenOnlyWhileItHasContent() throws {
    let model = DBPopupModel(title: "Título", message: "Mensaje", confirmTitle: "Continuar", cancelTitle: "Cancelar")
    func render(_ popup: DBPopupModel?) throws -> CGImage {
        let view = Color.white
            .frame(width: 320, height: 640)
            .dbPopup(popup) {} onCancel: {}
        return try #require(ImageRenderer(content: view).cgImage)
    }

    let plain = try render(nil)
    let covered = try render(model)
    #expect(plain.size == covered.size)
    #expect(try plain.pngData() != covered.pngData())
}
