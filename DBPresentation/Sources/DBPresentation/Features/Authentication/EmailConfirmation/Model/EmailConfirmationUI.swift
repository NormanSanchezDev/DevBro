//
//  EmailConfirmationUI.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 12/12/26.
//

import DBDesignSystem

public struct EmailConfirmationUI {
    let header = DBHeaderModel(title: "auth_confirmation_title", subtitle: "auth_confirmation_summary", bundle: .module)
    let resendButton = DBButtonModel(title: "auth_resend", bundle: .module)
    let signInButton = DBButtonModel(title: "auth_sign_in", type: .tertiary, bundle: .module)
    let restartButton = DBButtonModel(title: "auth_back_to_welcome", type: .tertiary, bundle: .module)
}
