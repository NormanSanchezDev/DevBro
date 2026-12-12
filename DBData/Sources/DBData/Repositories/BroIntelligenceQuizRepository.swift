//
//  BroIntelligenceQuizRepository.swift
//  DBData
//
//  Created by Norman Sánchez on 11/12/26.
//


import DBCore
import DBDomain
import DBShared

public struct BroIntelligenceQuizRepository: OnboardingQuizRepository {
    private let core: BroIntelligenceCore

    public init(core: BroIntelligenceCore) { self.core = core }

    public func generate(language: String) async throws -> [AssessmentQuestion] {
        do {
            return try await core.generateOnboardingQuestions(language: language).map {
                .init(title: $0.title, description: $0.description, swiftCode: $0.swiftCode,
                      options: $0.options, correctIndex: $0.correctIndex)
            }
        } catch is CancellationError {
            throw CancellationError()
        } catch IntelligenceError.modelUnavailable(.deviceNotEligible) {
            throw AssessmentError.deviceUnsupported
        } catch IntelligenceError.modelUnavailable(.appleIntelligenceNotEnabled) {
            throw AssessmentError.intelligenceDisabled
        } catch IntelligenceError.modelUnavailable(.modelNotReady) {
            throw AssessmentError.modelPreparing
        } catch {
            throw AssessmentError.generationFailed
        }
    }
}
