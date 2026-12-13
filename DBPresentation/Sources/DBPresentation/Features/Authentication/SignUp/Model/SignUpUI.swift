//
//  SignUpUI.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 12/12/26.
//

import DBDesignSystem
import DBDomain
import SwiftUI

public struct SignUpUI {
    let header = DBHeaderModel(title: "auth_sign_up", subtitle: "auth_sign_up_summary", bundle: .module)
    let email = DBInputModel(title: "auth_email", kind: .email, bundle: .module)
    let password = DBInputModel(title: "auth_password", kind: .newPassword, bundle: .module)
    let confirmation = DBInputModel(title: "auth_password_confirmation", kind: .newPassword, bundle: .module)
    let submitButton = DBButtonModel(title: "auth_sign_up", bundle: .module)
    let googleButton = DBGoogleButtonModel(title: "auth_google", bundle: .module)
    let providers: [AuthProvider]

    func requirements(for password: String) -> DBRequirementListModel {
        .init(items: PasswordRequirement.allCases.map { requirement in
            let key = Self.key(for: requirement)
            return .init(id: key, title: LocalizedStringKey(key), isMet: requirement.isSatisfied(by: password))
        }, bundle: .module)
    }

    func submissionPopup(message: FlowMessage) -> DBPopupModel {
        .init(title: "signup_failure_title", message: message.text, confirmTitle: "flow_retry",
              cancelTitle: "flow_cancel", bundle: .module, showsMascot: true)
    }

    func providerPopup(message: FlowMessage) -> DBPopupModel {
        .init(title: "auth_error_title", message: message.text, confirmTitle: "popup_understood",
              bundle: .module, showsMascot: true)
    }

    private static func key(for requirement: PasswordRequirement) -> String {
        switch requirement {
        case .minimumLength: "password_rule_length"
        case .uppercase: "password_rule_uppercase"
        case .number: "password_rule_number"
        case .specialCharacter: "password_rule_special"
        }
    }
}
