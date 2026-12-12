#if !targetEnvironment(simulator)
import DBCore
import Foundation
import FoundationModels
import Testing

@Test(.enabled(if: SystemLanguageModel.default.isAvailable, "Requires an available on-device model."))
func onboardingQuestionsGenerateOnDevice() async throws {
    let questions = try await BroIntelligenceCore().generateOnboardingQuestions(language: "Spanish")
    #expect(questions.count == 5)
    for question in questions {
        #expect(!question.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        #expect(!question.description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        #expect(Set(question.options).count == 4)
        #expect(question.options.indices.contains(question.correctIndex))
    }
}
#endif
