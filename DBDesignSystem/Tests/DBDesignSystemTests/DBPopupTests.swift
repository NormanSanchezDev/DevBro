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

@MainActor
@Test func popupWithoutACancelTitleShowsOneAction() throws {
    func render(_ cancelTitle: LocalizedStringKey?) throws -> CGImage {
        let model = DBPopupModel(title: "Título", message: "Mensaje", confirmTitle: "Entendido", cancelTitle: cancelTitle)
        let popup = DBPopup(model: model) {}
            .frame(width: 320, height: 640)
        return try #require(ImageRenderer(content: popup).cgImage)
    }

    let single = try render(nil)
    let pair = try render("Cancelar")
    #expect(try single.pngData() != pair.pngData())
}

@MainActor
@Test func popupWithMascotDrawsSomethingElse() throws {
    func render(_ showsMascot: Bool) throws -> CGImage {
        let model = DBPopupModel(title: "Título", message: "Mensaje", confirmTitle: "Comenzar", showsMascot: showsMascot)
        let popup = DBPopup(model: model) {}
            .frame(width: 320, height: 640)
        return try #require(ImageRenderer(content: popup).cgImage)
    }

    let plain = try render(false)
    let mascot = try render(true)
    #expect(try plain.pngData() != mascot.pngData())
}
