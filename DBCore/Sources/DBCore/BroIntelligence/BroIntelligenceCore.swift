//
//  BroIntelligenceCore.swift
//  DBCore
//
//  Created by Norman Sánchez on 10/12/26.
//

import FoundationModels

public struct BroIntelligenceCore: Sendable {

    private let orchestrator: BroOrchestrator
    private let fixedSession: FixedProfileSession?

    public init() {
        self.init(orchestrator: .init(model: FoundationModelsExecution(), catalog: .standard))
    }

    /// Uses one session with transcript history for calls to the string overload.
    /// Typed requests still use the orchestrator.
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

    public func generate(_ prompt: String) async throws -> String {
        if let fixedSession {
            return try await fixedSession.generate(prompt)
        }
        return try await generate(IntelligenceRequest(prompt))
    }

    public func generate(_ request: IntelligenceRequest) async throws -> String {
        try await orchestrator.execute(request)
    }
}
