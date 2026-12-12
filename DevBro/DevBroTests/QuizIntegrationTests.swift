#if !targetEnvironment(simulator)
import DBCore
import Foundation
import FoundationModels
import Testing

@Test(.enabled(if: SystemLanguageModel.default.isAvailable, "Requires an available on-device model."))
func assessmentResultIsExplainedOnDevice() async throws {
    let explanation = try await BroIntelligenceCore().explainAssessment(
        "Estimated level: junior. Strengths: testingAndQuality. To improve: concurrency.",
        language: "Spanish"
    )
    #expect(!explanation.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
}
#endif
