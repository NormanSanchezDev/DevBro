import FoundationModels
import Testing

struct GlossaryTool: Tool {
    @Generable
    struct Arguments {
        var term: String
    }

    enum LookupError: Error {
        case unknownTerm
    }

    let name = "lookupDevBroGlossary"
    let description = "Looks up the requested entry in the local DevBro glossary."

    func call(arguments: Arguments) async throws -> String {
        guard arguments.term.lowercased() == "sample" else { throw LookupError.unknownTerm }
        return "Blue Cedar"
    }
}

@Test func glossaryToolValidatesArgumentsAndReturnsStoredValue() async throws {
    let tool = GlossaryTool()
    #expect(try await tool.call(arguments: .init(term: "Sample")) == "Blue Cedar")
    await #expect(throws: GlossaryTool.LookupError.unknownTerm) {
        try await tool.call(arguments: .init(term: "missing"))
    }
}
