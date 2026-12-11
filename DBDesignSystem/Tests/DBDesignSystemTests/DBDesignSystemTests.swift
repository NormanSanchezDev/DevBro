import Testing
@testable import DBDesignSystem

@MainActor
@Test(arguments: ["\n", "\r\n"])
func fencedCodeSupportsUnixAndWindowsLineEndings(newline: String) {
    let fenced = ["```swift", "let value = 1", "```"].joined(separator: newline)
    #expect(CodeVisualizer.stripCodeFences(from: fenced) == "let value = 1")
}
