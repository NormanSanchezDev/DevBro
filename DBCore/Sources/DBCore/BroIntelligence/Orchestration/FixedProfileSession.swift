import FoundationModels

/// Owns the persistent session used by the explicit-profile string API.
///
/// The in-flight flag rejects a second call while the first response is suspended
/// and prevents overlapping operations on the same transcript.
actor FixedProfileSession {
    private let respond: (isolated FixedProfileSession, String) async throws -> String
    private var isResponding = false

    init(session: sending LanguageModelSession) {
        respond = { _, prompt in try await session.respond(to: prompt).content }
    }

    init(respond: @escaping @Sendable (String) async throws -> String) {
        self.respond = { _, prompt in try await respond(prompt) }
    }

    func generate(_ prompt: String) async throws -> String {
        try Task.checkCancellation()
        guard !isResponding else { throw IntelligenceError.concurrentRequests }
        isResponding = true
        defer { isResponding = false }
        let result = try await respond(self, prompt)
        try Task.checkCancellation()
        return result
    }
}
