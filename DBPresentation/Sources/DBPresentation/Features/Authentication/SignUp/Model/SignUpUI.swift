//
//  SignUpUI.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 12/12/26.
//

import DBDesignSystem
import DBDomain

public struct SignUpUI {
    let header = DBHeaderModel(title: "auth_sign_up", subtitle: "auth_sign_up_summary", bundle: .module)
    let email = DBInputModel(title: "auth_email", kind: .email, bundle: .module)
    let password = DBInputModel(title: "auth_password", kind: .newPassword, bundle: .module)
    let submitButton = DBButtonModel(title: "auth_sign_up", bundle: .module)
    let providers: [AuthProvider]
}
