//
//  BroIntelligenceCore.swift
//  DBCore
//
//  Created by Norman Sánchez on 10/12/26.
//

import FoundationModels

/// Generates text for software engineering and interface design requests.
///
/// Use a string when DevBro should infer the specialist and action. Supply an
/// ``IntelligenceRequest/Route`` when the calling feature already knows them.
///
/// ```swift
/// let intelligence = BroIntelligenceCore()
/// let response = try await intelligence.generate(
///     IntelligenceRequest(
///         "Compare MVVM and MVI for a modular Android app.",
///         route: .init(specialist: .developer(.android), action: .brainstorm, language: .kotlin)
///     )
/// )
/// ```
public struct BroIntelligenceCore: Sendable {

    private let orchestrator: BroOrchestrator
    private let fixedSession: FixedProfileSession?

    /// Creates an intelligence core backed by Apple's on-device language model.
    ///
    /// ## Example
    ///
    /// ```swift
    /// let intelligence = BroIntelligenceCore()
    /// ```
    public init() {
        self.init(orchestrator: .init(model: FoundationModelsExecution(), catalog: .standard))
    }

    /// Creates a core that reuses the supplied profile's session for string prompts.
    ///
    /// The session retains its transcript between calls. Overlapping string calls
    /// throw ``IntelligenceError/concurrentRequests``. Typed requests use independent
    /// routed sessions.
    ///
    /// - Parameter profile: The dynamic profile whose ownership transfers to the session.
    ///
    /// ## Example
    ///
    /// ```swift
    /// let mentor = BroIntelligenceCore(profile: DeveloperProfile(developerExpert: .iOS))
    /// let first = try await mentor.generate("What is an actor?")
    /// let followUp = try await mentor.generate("Show me an example of that.")
    /// ```
    public init<ProfileType: LanguageModelSession.DynamicProfile>(
        profile: sending ProfileType
    ) {
        self.init(
            orchestrator: .init(model: FoundationModelsExecution(), catalog: .standard),
            fixedSession: FixedProfileSession(session: LanguageModelSession(profile: profile))
        )
    }

    init(orchestrator: BroOrchestrator, fixedSession: FixedProfileSession? = nil) {
        self.orchestrator = orchestrator
        self.fixedSession = fixedSession
    }

    /// Generates a response to a text prompt.
    ///
    /// The default core infers a route and creates a fresh specialist session.
    /// A core initialized with a profile uses its existing conversation.
    ///
    /// - Parameter prompt: The user's request and any source material it references.
    /// - Returns: The model's generated text.
    /// - Throws: An ``IntelligenceError``, a Foundation Models error, or `CancellationError`.
    ///
    /// ## Example
    ///
    /// ```swift
    /// let answer = try await intelligence.generate("Review this function: func f() {}")
    /// ```
    public func generate(_ prompt: String) async throws -> String {
        if let fixedSession {
            return try await fixedSession.generate(prompt)
        }
        return try await generate(IntelligenceRequest(prompt))
    }

    /// Generates a response using the request's explicit or inferred route.
    ///
    /// An explicit route skips model-based analysis. Each call uses a new
    /// specialist session, so concurrent requests have independent histories.
    ///
    /// - Parameter request: The text to process and any routing requirements.
    /// - Returns: The model's generated text.
    /// - Throws: An ``IntelligenceError``, a Foundation Models error, or `CancellationError`.
    ///
    /// ## Example
    ///
    /// ```swift
    /// let answer = try await intelligence.generate(IntelligenceRequest(
    ///     "Explain coroutine cancellation.",
    ///     route: .init(specialist: .developer(.android), action: .think, language: .kotlin)
    /// ))
    /// ```
    public func generate(_ request: IntelligenceRequest) async throws -> String {
        try await orchestrator.execute(request)
    }

    /// Writes a short, personalized explanation of an assessment result in a request-local
    /// session. It only words the result: scoring stays with the caller.
    ///
    /// - Parameters:
    ///   - summary: The level, scores and areas of the result, as plain text.
    ///   - language: The language requested for the explanation.
    /// - Returns: The model's explanation.
    /// - Throws: An ``IntelligenceError`` if the model is unavailable, a Foundation
    ///   Models error, or `CancellationError`.
    ///
    /// ## Example
    ///
    /// ```swift
    /// let text = try await intelligence.explainAssessment(
    ///     "Level: junior. Strengths: testing. To improve: concurrency.",
    ///     language: "Spanish"
    /// )
    /// ```
    public func explainAssessment(_ summary: String, language: String) async throws -> String {
        try await orchestrator.explainAssessment(summary, language: language)
    }
}
