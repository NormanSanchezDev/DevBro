import DBDomain
import SwiftUI

/// A status or error that a flow reports to the user.
///
/// Domain errors are translated here so that views only deal with localized keys.
public enum FlowMessage: CaseIterable, Sendable {
    case saveFailed
    case linkFailed
    case invalidInput
    case invalidCredentials
    case emailUnconfirmed
    case unavailable
    case quizFailed
    case deviceUnsupported
    case intelligenceDisabled
    case modelPreparing
    case emailSent

    /// Translates an authentication failure. Unknown errors become ``unavailable``.
    public init(authentication error: any Error) {
        switch error as? AuthenticationError {
        case .invalidInput: self = .invalidInput
        case .invalidCredentials: self = .invalidCredentials
        case .confirmationRequired: self = .emailUnconfirmed
        case .invalidCallback: self = .linkFailed
        default: self = .unavailable
        }
    }

    /// Translates a quiz generation failure. Unknown errors become ``quizFailed``.
    public init(assessment error: any Error) {
        switch error as? AssessmentError {
        case .deviceUnsupported: self = .deviceUnsupported
        case .intelligenceDisabled: self = .intelligenceDisabled
        case .modelPreparing: self = .modelPreparing
        default: self = .quizFailed
        }
    }

    /// The key in this module's string catalog.
    public var key: String {
        switch self {
        case .saveFailed: "flow_save_failed"
        case .linkFailed: "flow_link_failed"
        case .invalidInput: "flow_invalid_input"
        case .invalidCredentials: "flow_invalid_credentials"
        case .emailUnconfirmed: "flow_email_unconfirmed"
        case .unavailable: "flow_unavailable"
        case .quizFailed: "flow_quiz_failed"
        case .deviceUnsupported: "flow_device_unsupported"
        case .intelligenceDisabled: "flow_intelligence_disabled"
        case .modelPreparing: "flow_model_preparing"
        case .emailSent: "flow_email_sent"
        }
    }

    /// The localized key that views display.
    public var text: LocalizedStringKey { LocalizedStringKey(key) }
}
