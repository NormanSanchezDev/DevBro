import Foundation
import Testing
@testable import DBDesignSystem

struct DBInlineMarkupTests {
    @Test(arguments: [
        ("  Hello \n  <b>world</b>  ", "Hello world"),
        ("One<br>two<br/>  three", "One\ntwo\nthree"),
        ("<p><span class=\"x\">Plain</span></p>", "Plain"),
        ("a < b &amp;&amp; c &gt; d", "a < b && c > d"),
        ("&quot;&apos;&#65;&#x42;&nbsp;&unknown;", "\"'AB\u{00A0}&unknown;"),
        ("<img src=\"https://example.com/a.png\">", ""),
    ])
    func rendersTheVisibleText(source: String, expected: String) {
        #expect(String(DBInlineMarkup.attributedString(from: source).characters) == expected)
    }

    @Test(arguments: [
        "<a href=\"https://example.com/?a=1&amp;b=2\">Docs <b>here</b></a>.",
        "<A HREF='https://example.com/?a=1&b=2'>Docs <STRONG>here</STRONG></A>.",
    ])
    func linksTheWholeLabelAndKeepsEmphasisInside(source: String) throws {
        let text = DBInlineMarkup.attributedString(from: source)
        #expect(String(text.characters) == "Docs here.")

        let linked = text.runs.filter { $0.link != nil }
        #expect(linked.map { String(text[$0.range].characters) }.joined() == "Docs here")
        #expect(linked.allSatisfy { $0.link?.absoluteString == "https://example.com/?a=1&b=2" })

        let strong = text.runs.filter { $0.inlinePresentationIntent == .stronglyEmphasized }
        #expect(strong.map { String(text[$0.range].characters) } == ["here"])
    }

    @Test func unclosedAndUnaddressedLinksDoNotBreakTheText() {
        let unclosed = DBInlineMarkup.attributedString(from: "See <a href=https://example.com>the docs")
        #expect(unclosed.runs.compactMap(\.link).count == 1)

        let unaddressed = DBInlineMarkup.attributedString(from: "<a name=\"top\">Top</a></b> <a href=\"\"> </a>")
        #expect(String(unaddressed.characters) == "Top")
        #expect(unaddressed.runs.compactMap(\.link).isEmpty)
    }
}
