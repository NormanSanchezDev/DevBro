import Foundation

/// A request, routing, or availability failure reported by DevBro Intelligence.
///
/// ## Example
///
/// ```swift
/// do {
///     answer = try await intelligence.generate(prompt)
/// } catch IntelligenceError.needsInformation(let question) {
///     followUpQuestion = question
/// } catch IntelligenceError.modelUnavailable(.appleIntelligenceNotEnabled) {
///     showsSettingsHint = true
/// }
/// ```
public enum IntelligenceError: LocalizedError, Equatable, Sendable {
    /// Why the default on-device model is unavailable.
    public enum Unavailability: Sendable, Equatable {
        /// The hardware is ineligible for the model.
        case deviceNotEligible
        /// Apple Intelligence is disabled in system settings.
        case appleIntelligenceNotEnabled
        /// The system model is preparing or downloading assets.
        case modelNotReady
        /// The system reported an unrecognized reason.
        case unknown
    }

    /// The routed request contains no text beyond whitespace.
    case emptyRequest
    /// The default model is unavailable for the associated reason.
    case modelUnavailable(Unavailability)
    /// The request needs clarification. The associated string is the question to present.
    case needsInformation(String)
    /// Request analysis marked the task unsupported and supplied a reason.
    case unsupportedRequest(String)
    /// The requested route cannot provide an essential capability.
    case unsupportedCapability(IntelligenceCapability)
    /// Analysis could not be decoded or did not yield a valid route.
    case invalidAnalysis
    /// The selected specialist has no catalog entry.
    case missingProfile(IntelligenceSpecialist)
    /// A capability binding references a tool that is missing from the catalog.
    case missingTool(String)
    /// The caller's explicit-profile session already has a request in flight.
    case concurrentRequests

    /// A user-facing description of the failure.
    public var errorDescription: String? {
        switch self {
        case .emptyRequest: "Enter a request to continue."
        case .modelUnavailable(.deviceNotEligible): "This device does not support the on-device language model."
        case .modelUnavailable(.appleIntelligenceNotEnabled): "Enable Apple Intelligence to use DevBro Intelligence."
        case .modelUnavailable(.modelNotReady): "The on-device language model is still getting ready."
        case .modelUnavailable(.unknown): "The on-device language model is unavailable."
        case .needsInformation(let question): question
        case .unsupportedRequest(let reason): reason
        case .unsupportedCapability(let capability):
            switch capability {
            case .imageAnalysis: "DevBro Intelligence currently accepts text. Describe the interface or paste relevant text."
            case .codeValidation: "DevBro Intelligence cannot independently compile, run, or validate code."
            case .externalRetrieval: "DevBro Intelligence cannot retrieve external material. Paste the relevant content."
            default: "The requested capability is unavailable for this operation."
            }
        case .invalidAnalysis: "The request could not be interpreted. Try rephrasing it."
        case .missingProfile: "The requested specialist is unavailable."
        case .missingTool: "A capability required for the request is unavailable."
        case .concurrentRequests: "This session is already processing a request."
        }
    }
}
