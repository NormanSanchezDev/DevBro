//
//  EmailAddressIssue+Message.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 12/12/26.
//

import DBDomain
import SwiftUI

extension EmailAddressIssue {
    /// The localized key shown under the email field.
    var message: LocalizedStringKey {
        switch self {
        case .empty: "email_error_empty"
        case .missingAt: "email_error_missing_at"
        case .missingDot: "email_error_missing_dot"
        case .tooShort: "email_error_short"
        case .invalidFormat: "email_error_format"
        }
    }
}
