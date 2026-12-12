import SwiftUI
import Testing
@testable import DBDesignSystem

@MainActor
@Test(arguments: [DynamicTypeSize.large, .accessibility3])
func selectingButtonCardChangesOnlyTheIndicator(textSize: DynamicTypeSize) throws {
    func render(_ state: DBCheckState) throws -> CGImage {
        let card = DBButtonCard(model: .init(
            title: "Empiezo desde cero",
            subtitle: "Quiero aprender a programar paso a paso.",
            checkState: state
        )) {}
        .environment(\.dynamicTypeSize, textSize)
        .frame(width: 260)
        return try #require(ImageRenderer(content: card).cgImage)
    }

    let unchecked = try render(.unchecked)
    let checked = try render(.checked)
    #expect(unchecked.size == checked.size)
    #expect(try unchecked.pngData() != checked.pngData())

    func textRegion(_ image: CGImage) throws -> Data {
        let pixels = image
        let region = CGRect(x: 0, y: 0, width: pixels.width - 90, height: pixels.height)
        let cropped = try #require(pixels.cropping(to: region))
        return try cropped.pngData()
    }

    let uncheckedText = try textRegion(unchecked)
    let checkedText = try textRegion(checked)
    #expect(uncheckedText == checkedText)
}

@MainActor
@Test func standaloneCheckPreservesItsSizeAndShowsDistinctStates() throws {
    func render(_ state: DBCheckState) throws -> CGImage {
        let check = DBCheck(model: .init(
            title: .init("Recibir avisos"),
            body: .init("Solo para nuevos retos."),
            state: state,
            onChange: { _ in }
        ))
        return try #require(ImageRenderer(content: check).cgImage)
    }

    let checked = try render(.checked)
    let unchecked = try render(.unchecked)
    let disabled = try render(.disabled)
    #expect(checked.size.height >= DBSize.minimumTouchTarget)
    #expect(checked.size == unchecked.size)
    #expect(unchecked.size == disabled.size)
    #expect(try checked.pngData() != unchecked.pngData())
    #expect(try unchecked.pngData() != disabled.pngData())
}
