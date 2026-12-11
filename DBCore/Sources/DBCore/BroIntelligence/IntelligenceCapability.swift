import FoundationModels

/// A capability that a request can require before execution.
///
/// The catalog checks each required capability against the selected route.
/// A capability case describes a need and may be unavailable at runtime.
@Generable
public enum IntelligenceCapability: String, CaseIterable, Sendable {
    /// Model-authored code or examples.
    case codeGeneration
    /// Analysis of code provided as text.
    case codeReview
    /// Model reasoning about design principles and guidelines.
    case designKnowledge
    /// Inspection of image data.
    case imageAnalysis
    /// Independent verification, compilation, or execution of code.
    case codeValidation
    /// Retrieval of information from an external source.
    case externalRetrieval
    /// A capability outside the defined cases.
    case other
}
