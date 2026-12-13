//
//  DBChatSegment.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 13/12/26.
//

/// A stretch of a chat message: prose, or the content of a fenced code block.
enum DBChatSegment: Equatable {
    case prose(String)
    case code(String)

    /// Splits a message at its code fences. An unclosed block lasts until the end.
    static func segments(of text: String) -> [DBChatSegment] {
        var segments: [DBChatSegment] = []
        var lines: [Substring] = []
        var insideCode = false

        func close() {
            let content = lines.joined(separator: "\n").trimmingCharacters(in: .newlines)
            lines = []
            guard !content.isEmpty else { return }
            segments.append(insideCode ? .code(content) : .prose(content))
        }

        for line in text.split(separator: "\n", omittingEmptySubsequences: false) {
            if line.drop(while: \.isWhitespace).hasPrefix("```") {
                close()
                insideCode.toggle()
            } else {
                lines.append(line)
            }
        }
        close()
        return segments
    }
}
