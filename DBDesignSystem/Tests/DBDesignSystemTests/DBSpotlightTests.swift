import SwiftUI
import Testing
@testable import DBDesignSystem

@MainActor
@Test(arguments: [DBQuestionCardPart.title, .answers])
func spotlightDimsTheScreenAroundItsTarget(part: DBQuestionCardPart) throws {
    func render(_ target: AnyHashable?) throws -> CGImage {
        let card = DBQuestionCard(model: .init(
            questionTitle: .init("Pregunta", type: .title),
            questionDescription: .init("Descripción"),
            questionCode: "print(1)",
            disclaimer: .init("Selecciona una respuesta"),
            answers: [.init(title: .init("Respuesta"), state: .unchecked, onChange: { _ in })]
        ))
        let view = card
            .frame(width: 320, height: 640)
            .dbSpotlight(
                target: target,
                tip: .init(title: "Título", description: "Descripción", buttonTitle: "Continuar")
            ) {}
        return try #require(ImageRenderer(content: view).cgImage)
    }

    let plain = try render(nil)
    let highlighted = try render(AnyHashable(part))
    #expect(plain.size == highlighted.size)
    #expect(try plain.pngData() != highlighted.pngData())
}

@MainActor
@Test func questionCardRendersWithoutDescriptionOrCode() throws {
    let card = DBQuestionCard(model: .init(
        questionTitle: .init("Pregunta", type: .title),
        disclaimer: .init("Selecciona una respuesta"),
        answers: [.init(title: .init("Respuesta"), state: .checked, onChange: { _ in }, identifier: "answer_a")]
    ))
    let renderer = ImageRenderer(content: card.frame(width: 320, height: 480))
    #expect(try #require(renderer.cgImage).width == 320)
}

@Test func spotlightShapeKeepsItsHoleWhenAnimated() {
    var shape = DBSpotlightShape(hole: CGRect(x: 1, y: 2, width: 3, height: 4))
    shape.animatableData = CGRect(x: 10, y: 20, width: 30, height: 40).animatableData
    #expect(shape.hole == CGRect(x: 10, y: 20, width: 30, height: 40))

    let path = shape.path(in: CGRect(x: 0, y: 0, width: 100, height: 100))
    #expect(!path.contains(CGPoint(x: 25, y: 40), eoFill: true))
    #expect(path.contains(CGPoint(x: 80, y: 80), eoFill: true))
}
