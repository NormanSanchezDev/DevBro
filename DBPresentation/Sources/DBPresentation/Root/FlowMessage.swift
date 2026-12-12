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
        case .emailSent: "flow_email_sent"
        }
    }

    /// The localized key that views display.
    public var text: LocalizedStringKey { LocalizedStringKey(key) }
}
