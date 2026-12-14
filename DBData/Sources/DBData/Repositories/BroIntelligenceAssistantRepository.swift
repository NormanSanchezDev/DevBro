//
//  BroIntelligenceAssistantRepository.swift
//  DBData
//
//  Created by Norman Sánchez on 13/12/26.
//

import DBCore
import DBDomain
import FoundationModels

/// Adapts DevBro Intelligence to the assistant of the domain.
public struct BroIntelligenceAssistantRepository: ChatAssistantRepository {
    private let core: BroIntelligenceCore

    public init(core: BroIntelligenceCore) { self.core = core }

    public func reply(to message: String, context: AssistantContext) async throws -> String {
        do {
            return try await core.reply(to: message, context: .init(
                turns: context.messages.map {
                    .init(speaker: $0.role == .user ? .user : .assistant, text: $0.text)
                },
                summary: context.summary,
                excerpts: context.excerpts,
                memories: context.memories
            ))
        } catch {
            throw Self.translate(error)
        }
    }

    public func summarize(previous: String?, messages: [ChatMessage]) async throws -> String {
        let lines = messages.map { "\($0.role == .user ? "Person" : "DevBro"): \($0.text.prefix(600))" }
        let transcript = ([previous.map { "Previous summary: \($0)" }].compactMap { $0 } + lines)
            .joined(separator: "\n")
        do {
            return try await core.summarize(transcript)
        } catch {
            throw Self.translate(error)
        }
    }

    public func memory(question: String, answer: String) async throws -> MemoryDraft {
        do {
            let extraction = try await core.extractMemory(question: question, answer: answer)
            return MemoryDraft(text: extraction.fact, concepts: extraction.concepts)
        } catch {
            throw Self.translate(error)
        }
    }

    static func translate(_ error: any Error) -> any Error {
        if error is CancellationError { return error }
        guard case IntelligenceError.modelUnavailable(let reason) = error else { return AssistantError.failed }
        return switch reason {
        case .deviceNotEligible: AssistantError.unavailable(.deviceNotEligible)
        case .appleIntelligenceNotEnabled: AssistantError.unavailable(.notEnabled)
        case .modelNotReady, .unknown: AssistantError.unavailable(.notReady)
        }
    }
}
