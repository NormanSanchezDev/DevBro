//
//  CodeVisualizer.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 10/12/26.
//

import SwiftUI
import Foundation

///
/// CodeVisualizer is a component to show to users generated code from FoundationModels
/// Params:
/// - code: String value with some codde as
/// ```swift
/// import SwiftUI
///
/// public struct SomeView: View {
///
/// }
/// ```
///
@available(iOS 26.0, macOS 26.0, *)
@MainActor
public struct CodeVisualizer: View {
    
    public let code: String
    
    private let clipboardProvider: any CodeClipboardProvider
    
    @Environment(\.colorScheme)
    private var colorScheme
    
    @State
    private var isCopied = false
    
    @State
    private var resetTask: Task<Void, Never>?
    
    public init(
        code: String,
        clipboardProvider: any CodeClipboardProvider = DefaultClipboardProvider()
    ) {
        self.code = code
        self.clipboardProvider = clipboardProvider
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
                    .font(
                        .system(
                            size: 13,
                            weight: .regular,
                            design: .monospaced
                        )
                    )
                    .lineSpacing(4)
                    .textSelection(.enabled)
                    .padding(16)
                    .padding(.trailing, 48)
                    .frame(
                        maxWidth: .infinity,
                        alignment: .leading
                    )
            }
            
            Button(action: copyToClipboard) {
                Image(
                    systemName: isCopied
                    ? "checkmark"
                    : "doc.on.doc"
                )
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(
                    isCopied ? .green : .primary
                )
                .contentTransition(.symbolEffect(.replace))
            }
            .buttonStyle(.glass)
            .accessibilityLabel(
                isCopied ? "Copied" : "Copy code"
            )
            .padding(10)
        }
        .background(theme.background)
        .clipShape(
            RoundedRectangle(
                cornerRadius: 14,
                style: .continuous
            )
        )
        .overlay {
            RoundedRectangle(
                cornerRadius: 14,
                style: .continuous
            )
            .strokeBorder(
                .primary.opacity(0.08),
                lineWidth: 1
            )
        }
        .onDisappear {
            resetTask?.cancel()
        }
    }
    
    // MARK: - Clipboard
    
    private func copyToClipboard() {
        clipboardProvider.copy(cleanedCode)
        
        resetTask?.cancel()
        
        withAnimation(.snappy(duration: 0.2)) {
            isCopied = true
        }
        
        resetTask = Task {
            try? await Task.sleep(for: .seconds(2))
            
            guard !Task.isCancelled else {
                return
            }
            
            withAnimation(.snappy(duration: 0.2)) {
                isCopied = false
            }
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
                #"\b(?:import|public|private|fileprivate|internal|open|struct|class|enum|protocol|extension|func|var|let|some|any|return|if|else|switch|case|default|for|while|in|guard|self|Self|super|init|true|false|nil|static|mutating|async|await|throws|try)\b"#,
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
        
        return result
    }
}

#if DEBUG
#Preview {
    VStack(alignment: .leading){
        Text("Code Visualizer Preview")
            .font(.system(size: 30))
            .padding(20)
            .fontDesign(Font.Design.default)
            .fontWidth(.condensed)
            .fontWeight(.bold)
            .foregroundStyle(Color.primary)
        Text("Use this component to show code to users around DevBro application.")
            .padding(.horizontal, 20)
            .font(.system(size: 18))
            .fontDesign(Font.Design.default)
            .fontWidth(.standard)
            .fontWeight(.regular)
            .foregroundStyle(.black.opacity(0.66))
        
        Text("Way to use:")
            .padding(.top, 20)
            .font(.system(size: 12))
            .fontWeight(.medium)
            .padding(.horizontal, 20)
        CodeVisualizer(code: """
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
        .padding(.horizontal, 20)
    }
}
#endif
