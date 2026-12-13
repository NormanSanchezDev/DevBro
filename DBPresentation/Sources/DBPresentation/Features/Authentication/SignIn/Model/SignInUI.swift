//
//  SignInUI.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 12/12/26.
//

import DBDesignSystem
import DBDomain

public struct SignInUI {
    let header = DBHeaderModel(title: "auth_sign_in", subtitle: "auth_sign_in_summary", bundle: .module)
    let email = DBInputModel(title: "auth_email", kind: .email, bundle: .module)
    let password = DBInputModel(title: "auth_password", kind: .password, bundle: .module)
    let submitButton = DBButtonModel(title: "auth_sign_in", bundle: .module)
    let googleButton = DBGoogleButtonModel(title: "auth_google", bundle: .module)
    let providers: [AuthProvider]
}
