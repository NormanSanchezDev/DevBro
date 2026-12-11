import Foundation

public enum IntelligenceError: LocalizedError, Equatable, Sendable {
    public enum Unavailability: Sendable, Equatable {
        case deviceNotEligible
        case appleIntelligenceNotEnabled
        case modelNotReady
        case unknown
    }

    case emptyRequest
    case modelUnavailable(Unavailability)
    case needsInformation(String)
    case unsupportedRequest(String)
    case unsupportedCapability(IntelligenceCapability)
    case invalidAnalysis
    case missingProfile(IntelligenceSpecialist)
    case missingTool(String)
    case concurrentRequests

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
