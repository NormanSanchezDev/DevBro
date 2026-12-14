//
//  CodeVisualizer.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 10/12/26.
//

import SwiftUI
import Foundation

/// Renders Swift or Java source with syntax highlighting and a share action.
///
/// Supply plain source or a fenced block. The share sheet, which offers Copy,
/// receives the same source shown in the view, with the surrounding fence removed.
/// Long lines scroll horizontally.
///
/// ## Example
///
/// ```swift
/// CodeVisualizer(code: """
///     let name = "DevBro"
///     print(name)
///     """)
///     .frame(height: DBSize.size200)
/// ```
@available(iOS 26.0, macOS 26.0, *)
@MainActor
public struct DBCodeVisualizer: View {
    @Environment(\.dbTheme) var dbTheme

    /// The source as supplied, including any surrounding fence.
    public let code: String

    private let highlightedLine: Int?

    @Environment(\.colorScheme)
    private var colorScheme

    /// Creates a viewer for a snippet.
    ///
    /// - Parameters:
    ///   - code: Plain Swift, Java or JavaScript source, or a fenced block.
    ///   - highlightedLine: The line, starting at one, marked as the one running.
    public init(code: String, highlightedLine: Int? = nil) {
        self.code = code
        self.highlightedLine = highlightedLine
    }
    
    private var theme: SwiftSyntaxTheme {
        .xcode(colorScheme: colorScheme)
    }
    
    private var cleanedCode: String {
        Self.stripCodeFences(from: code)
    }
    
    public var body: some View {
        ZStack(alignment: .topTrailing) {
            
            ScrollView(
                [.horizontal, .vertical],
                showsIndicators: true
            ) {
                Text(highlightSwift(cleanedCode))
                    .font(.system(.footnote, design: .monospaced))
                    .lineSpacing(DBSpacing.space4)
                    .textSelection(.enabled)
                    .padding(DBSpacing.space16)
                    .padding(.trailing, DBSpacing.space64)
                    .frame(
                        maxWidth: .infinity,
                        alignment: .leading
                    )
            }
            .defaultScrollAnchor(.topLeading)

            ShareLink(item: cleanedCode) {
                Image(systemName: "clipboard")
                    .resizable()
                    .scaledToFit()
                    .frame(width: DBSize.size20, height: DBSize.size20)
                    .foregroundStyle(dbTheme.colors.accent)
                    .frame(width: DBSize.minimumTouchTarget, height: DBSize.minimumTouchTarget)
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .glassEffect(.regular.interactive(), in: .circle)
            .dbSpotlightTarget(DBCodeVisualizerPart.copyButton)
            .accessibilityLabel(Text("code_share", bundle: .module))
            .padding(DBSpacing.space10)
        }
        .background(theme.background)
        .clipShape(
            RoundedRectangle(
                cornerRadius: DBRadius.radius14,
                style: .continuous
            )
        )
        .overlay {
            RoundedRectangle(
                cornerRadius: DBRadius.radius14,
                style: .continuous
            )
            .strokeBorder(
                .primary.opacity(0.08),
                lineWidth: DBSize.hairline
            )
        }
    }

    // MARK: - Code Cleaning
    
    static func stripCodeFences(
        from raw: String
    ) -> String {
        
        var result = raw.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        
        guard result.hasPrefix("```") else {
            return result
        }
        
        if let newline = result.firstIndex(where: \.isNewline) {
            result = String(result[result.index(after: newline)...])
        } else {
            return ""
        }
        
        if result.hasSuffix("```") {
            result.removeLast(3)
        }
        
        return result.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
    }
    
    /// The range of a line, starting at one, or `nil` when the source is shorter.
    static func range(ofLine number: Int, in source: String) -> Range<String.Index>? {
        let lines = source.split(separator: "\n", omittingEmptySubsequences: false)
        guard lines.indices.contains(number - 1) else { return nil }
        let line = lines[number - 1]
        return line.startIndex..<line.endIndex
    }

    // MARK: - Syntax Highlighting
    
    private func highlightSwift(
        _ source: String
    ) -> AttributedString {
        
        var result = AttributedString(source)
        result.foregroundColor = theme.foreground
        
        let rules: [(String, Color)] = [
            
            (
                #"\b\d+(?:\.\d+)?\b"#,
                theme.number
            ),
            
            (
                #"\b[A-Z][A-Za-z0-9_]*\b"#,
                theme.type
            ),
            
            (
                #"\b(?:struct|class|enum|protocol|extension)\s+([A-Z][A-Za-z0-9_]*)"#,
                theme.declaration
            ),
            
            (
                #"\b(?:import|public|private|fileprivate|internal|open|struct|class|enum|protocol|extension|func|var|let|some|any|return|if|else|switch|case|default|for|while|in|guard|self|Self|super|init|function|const|true|false|nil|static|mutating|async|await|throws|try|int|long|double|float|boolean|void|new|final|this|interface|extends|implements|record|synchronized|catch|throw)\b"#,
                theme.keyword
            ),
            
            (
                #"@[A-Za-z_][A-Za-z0-9_]*"#,
                theme.attribute
            ),
            
            (
                #"\b[A-Za-z_][A-Za-z0-9_]*(?=\s*\()"#,
                theme.function
            ),
            
            (
                #""(?:\\.|[^"\\])*""#,
                theme.string
            ),
            
            (
                #"//[^\n]*|/\*[\s\S]*?\*/"#,
                theme.comment
            )
        ]
        
        let fullRange = NSRange(
            source.startIndex..<source.endIndex,
            in: source
        )
        
        for (pattern, color) in rules {
            
            guard let regex = try? NSRegularExpression(
                pattern: pattern
            ) else {
                continue
            }
            
            for match in regex.matches(
                in: source,
                range: fullRange
            ) {
                
                guard
                    let stringRange = Range(
                        match.range,
                        in: source
                    ),
                    let attributedRange = Range(
                        stringRange,
                        in: result
                    )
                        else {
                    continue
                }
                
                result[attributedRange].foregroundColor = color
            }
        }

        if let highlightedLine,
           let line = Self.range(ofLine: highlightedLine, in: source),
           let marked = Range(line, in: result) {
            result[marked].backgroundColor = dbTheme.colors.selection
        }

        return result
    }
}

#if DEBUG
#Preview {
    VStack(alignment: .leading){
        Text("Code Visualizer Preview")
            .font(.system(size: 30))
            .padding(DBSpacing.space20)
            .fontDesign(Font.Design.default)
            .fontWidth(.condensed)
            .fontWeight(.bold)
            .foregroundStyle(Color.primary)
        Text("Use this component to show code to users around DevBro application.")
            .padding(.horizontal, DBSpacing.space20)
            .font(.system(size: 18))
            .fontDesign(Font.Design.default)
            .fontWidth(.standard)
            .fontWeight(.regular)
            .foregroundStyle(.black.opacity(0.66))
        
        Text("Way to use:")
            .padding(.top, DBSpacing.space20)
            .font(.system(size: 12))
            .fontWeight(.medium)
            .padding(.horizontal, DBSpacing.space20)
        DBCodeVisualizer(code: """
```swift

import DBDesignSystem
import SwiftUI

public struct CustomView: View {

    public var body: some View {
        VStack(alignment: .leading) {
            CodeVisualizer(code: <STRING CODE>)
        }
    }
}

```
"""
        )
        .padding(.horizontal, DBSpacing.space20)
    }
}
#endif
