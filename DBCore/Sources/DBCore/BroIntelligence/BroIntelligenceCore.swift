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
    public func generate(_ request: IntelligenceRequest) async throws -> String {
        try await orchestrator.execute(request)
    }
    /// Generates structured programming questions in a request-local session.
    public func generateOnboardingQuestions(language: String) async throws -> [GeneratedAssessmentQuestion] {
        try await orchestrator.generateOnboardingQuestions(language: language)
    }
}
