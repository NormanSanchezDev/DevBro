import SwiftUI
import Testing
@testable import DBDesignSystem

@MainActor
@Test(arguments: [DynamicTypeSize.large, .accessibility3])
func buttonCardRendersTitleWithAndWithoutSubtitle(textSize: DynamicTypeSize) throws {
    func render(_ subtitle: LocalizedStringKey?) throws -> CGImage {
        let card = DBButtonCard(model: .init(title: "Empiezo desde cero", subtitle: subtitle)) {}
            .environment(\.dynamicTypeSize, textSize)
            .frame(width: 260)
        return try #require(ImageRenderer(content: card).cgImage)
    }

    let compact = try render(nil)
    let detailed = try render("Quiero aprender a programar paso a paso.")
    #expect(compact.width == detailed.width)
    #expect(compact.height < detailed.height)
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
