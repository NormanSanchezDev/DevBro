import SwiftUI
import Testing
@testable import DBDesignSystem

struct DBTextTests {
    @Test func tintingKeepsAColorTheModelAlreadySets() {
        #expect(DBTextModel("title").tinted(.purple).customColor == .purple)
        #expect(DBTextModel("title", customColor: .red).tinted(.purple).customColor == .red)
    }

    @MainActor @Test func localizedHTMLOnlyLinksTheLabelWithoutUnderlining() throws {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("DBTextTests-\(UUID().uuidString).bundle")
        defer { try? FileManager.default.removeItem(at: folder) }

        for (language, label) in [("en", "Text"), ("es", "Texto")] {
            let localization = folder.appendingPathComponent("\(language).lproj")
            try FileManager.default.createDirectory(at: localization, withIntermediateDirectories: true)
            let strings = """
            "text_example" = "<b>\(label)</b> <a href=\\"https://www.google.com\\"> Google </a>";
            """
            try strings.write(to: localization.appendingPathComponent("Localizable.strings"), atomically: true, encoding: .utf8)
        }

        let bundle = try #require(Bundle(url: folder))
        let locale = Locale(identifier: "es")
        let model = DBTextModel(LocalizedStringKey("text_example"), customColor: .black, bundle: bundle)
        let plainModel = DBTextModel("text_example", isFromHtml: false, bundle: bundle)
        #expect(plainModel.localizedHTML(locale: locale) == nil)
        let richModel = DBTextModel("text_example", isFromHtml: true, bundle: bundle)
        #expect(richModel.localizedHTML(locale: locale) != nil)
        let text = try #require(model.localizedHTML(locale: locale))
        #expect(String(text.characters) == "Texto Google")

        let runs = Array(text.runs)
        let bold = try #require(runs.first { $0.inlinePresentationIntent == .stronglyEmphasized })
        #expect(String(text[bold.range].characters) == "Texto")

        let links = runs.filter { $0.link != nil }
        #expect(links.count == 1)
        let link = try #require(links.first)
        #expect(String(text[link.range].characters) == "Google")
        #expect(link.link?.absoluteString == "https://www.google.com")
        #expect(link.underlineStyle == nil)

        let actual = DBText(model: model)
            .environment(\.locale, locale)
            .tint(.black)
        var expectedText = AttributedString("Texto Google")
        let boldRange = try #require(expectedText.range(of: "Texto"))
        expectedText[boldRange].inlinePresentationIntent = .stronglyEmphasized
        let expected = Text(expectedText)
            .foregroundStyle(.black)
            .dbTypography(DBTypography().body)
        let actualImage = try #require(ImageRenderer(content: actual).cgImage).pngData()
        let expectedImage = try #require(ImageRenderer(content: expected).cgImage).pngData()
        #expect(actualImage == expectedImage)
    }
}
