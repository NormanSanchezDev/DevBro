import Foundation

/// Converts the inline markup that `DBText` supports into an `AttributedString`.
///
/// `<a href>` becomes a link, `<b>` and `<strong>` become strong emphasis and `<br>`
/// becomes a line break. Other tags are dropped, character references are decoded and
/// source whitespace collapses as it does in HTML. Nothing is loaded from the network.
struct DBInlineMarkup {
    private var result = AttributedString()
    private var strongDepth = 0
    private var link: (url: URL, start: Int)?

    static func attributedString(from source: String) -> AttributedString {
        var parser = DBInlineMarkup()
        var cursor = source.startIndex
        for match in source.matches(of: #/</?[A-Za-z](?:[^<>"']|"[^"]*"|'[^']*')*>/#) {
            parser.append(source[cursor..<match.range.lowerBound])
            parser.apply(source[match.range])
            cursor = match.range.upperBound
        }
        parser.append(source[cursor...])
        parser.closeLink()
        return parser.trimmed()
    }

    private mutating func apply(_ tag: Substring) {
        let isClosing = tag.hasPrefix("</")
        let name = tag.drop { $0 == "<" || $0 == "/" }.prefix { $0.isLetter || $0.isNumber }.lowercased()
        switch name {
        case "b", "strong":
            strongDepth = max(0, strongDepth + (isClosing ? -1 : 1))
        case "br":
            result.append(AttributedString("\n"))
        case "a":
            closeLink()
            if !isClosing, let url = Self.destination(of: tag) {
                link = (url, result.characters.count)
            }
        default:
            break
        }
    }

    private mutating func append(_ text: Substring) {
        var collapsed = String(text).replacing(#/[ \t\r\n]+/#, with: " ")
        if collapsed.hasPrefix(" "), result.characters.last.map({ $0 == " " || $0 == "\n" }) ?? true {
            collapsed.removeFirst()
        }
        guard !collapsed.isEmpty else { return }
        var piece = AttributedString(Self.decodingReferences(in: collapsed))
        if strongDepth > 0 {
            piece.inlinePresentationIntent = .stronglyEmphasized
        }
        result.append(piece)
    }

    private mutating func closeLink() {
        guard let link else { return }
        self.link = nil
        let start = result.characters.index(result.startIndex, offsetBy: link.start)
        if let label = Self.visibleRange(in: result, within: start..<result.endIndex) {
            result[label].link = link.url
        }
    }

    private func trimmed() -> AttributedString {
        guard let visible = Self.visibleRange(in: result, within: result.startIndex..<result.endIndex) else {
            return AttributedString()
        }
        return AttributedString(result[visible])
    }

    private static func visibleRange(
        in string: AttributedString,
        within range: Range<AttributedString.Index>
    ) -> Range<AttributedString.Index>? {
        let characters = string.characters[range]
        guard let start = characters.firstIndex(where: { !$0.isWhitespace }),
              let end = characters.lastIndex(where: { !$0.isWhitespace }) else {
            return nil
        }
        return start..<string.characters.index(after: end)
    }

    private static func destination(of tag: Substring) -> URL? {
        guard let match = tag.firstMatch(of: #/(?i)\shref\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s>]+))/#),
              let value = match.output.1 ?? match.output.2 ?? match.output.3 else {
            return nil
        }
        return URL(string: decodingReferences(in: String(value)))
    }

    private static func decodingReferences(in text: String) -> String {
        text.replacing(#/&(#[xX][0-9A-Fa-f]+|#[0-9]+|[A-Za-z]+);/#) { match in
            character(for: match.output.1) ?? String(match.output.0)
        }
    }

    private static func character(for reference: Substring) -> String? {
        switch reference {
        case "amp": return "&"
        case "lt": return "<"
        case "gt": return ">"
        case "quot": return "\""
        case "apos": return "'"
        case "nbsp": return "\u{00A0}"
        default:
            guard reference.hasPrefix("#") else { return nil }
            let digits = reference.dropFirst()
            let isHexadecimal = digits.hasPrefix("x") || digits.hasPrefix("X")
            let value = isHexadecimal ? UInt32(digits.dropFirst(), radix: 16) : UInt32(digits)
            return value.flatMap(Unicode.Scalar.init).map { String($0) }
        }
    }
}
