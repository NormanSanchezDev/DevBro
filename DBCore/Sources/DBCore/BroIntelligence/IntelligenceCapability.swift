import FoundationModels

@Generable
public enum IntelligenceCapability: String, CaseIterable, Sendable {
    case codeGeneration
    case codeReview
    case designKnowledge
    case imageAnalysis
    case codeValidation
    case externalRetrieval
    case other
}
