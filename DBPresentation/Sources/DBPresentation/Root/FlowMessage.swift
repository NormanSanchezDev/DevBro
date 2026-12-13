import DBDomain
import SwiftUI

/// A status or error that a flow reports to the user.
///
/// Domain errors are translated here so that views only deal with localized keys.
public enum FlowMessage: CaseIterable, Sendable {
    case saveFailed
    case linkFailed
    case linkExpired
    case linkNeedsSignIn
    case invalidInput
    case invalidCredentials
    case emailUnconfirmed
    case unavailable
    case rateLimited
    case quizFailed
    case emailSent
    case practiceFailed
    case assistantNotEligible
    case assistantNotEnabled
    case assistantNotReady
    case assistantFailed
    case storageFailed

    /// Translates an assistant failure. Unknown errors become ``assistantFailed``.
    public init(assistant error: any Error) {
        switch error as? AssistantError {
        case .unavailable(.deviceNotEligible): self = .assistantNotEligible
        case .unavailable(.notEnabled): self = .assistantNotEnabled
        case .unavailable(.notReady): self = .assistantNotReady
        case .failed, nil: self = .assistantFailed
        }
    }

    /// Translates an authentication failure. Unknown errors become ``unavailable``.
    public init(authentication error: any Error) {
        switch error as? AuthenticationError {
        case .invalidInput: self = .invalidInput
        case .invalidCredentials: self = .invalidCredentials
        case .confirmationRequired: self = .emailUnconfirmed
        case .invalidCallback: self = .linkFailed
        case .linkExpired: self = .linkExpired
        case .rateLimited: self = .rateLimited
        default: self = .unavailable
        }
    }

    /// The key in this module's string catalog.
    public var key: String {
        switch self {
        case .saveFailed: "flow_save_failed"
        case .linkFailed: "flow_link_failed"
        case .linkExpired: "flow_link_expired"
        case .linkNeedsSignIn: "flow_link_sign_in"
        case .invalidInput: "flow_invalid_input"
        case .invalidCredentials: "flow_invalid_credentials"
        case .emailUnconfirmed: "flow_email_unconfirmed"
        case .unavailable: "flow_unavailable"
        case .rateLimited: "flow_rate_limited"
        case .quizFailed: "flow_quiz_failed"
        case .emailSent: "flow_email_sent"
        case .practiceFailed: "flow_practice_failed"
        case .assistantNotEligible: "flow_assistant_not_eligible"
        case .assistantNotEnabled: "flow_assistant_not_enabled"
        case .assistantNotReady: "flow_assistant_not_ready"
        case .assistantFailed: "flow_assistant_failed"
        case .storageFailed: "flow_storage_failed"
        }
    }

    /// The key of the title of the dialog that shows this message.
    public var titleKey: String {
        switch self {
        case .linkFailed, .linkExpired, .linkNeedsSignIn: "notice_link_title"
        case .invalidInput, .invalidCredentials, .emailUnconfirmed: "auth_error_title"
        case .emailSent: "notice_email_sent_title"
        case .saveFailed, .quizFailed, .unavailable, .rateLimited, .practiceFailed, .storageFailed,
             .assistantNotEligible, .assistantNotEnabled, .assistantNotReady, .assistantFailed: "notice_error_title"
        }
    }

    /// The localized key that views display.
    public var text: LocalizedStringKey { LocalizedStringKey(key) }
}
