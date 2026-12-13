//
//  TouchPointRegistrationUI.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 12/12/26.
//

import DBDesignSystem

public struct TouchPointRegistrationUI {
    let header = DBHeaderModel(title: "registration_title", subtitle: "registration_summary", bundle: .module)
    let button = DBButtonModel(title: "auth_sign_up", bundle: .module)
    let signUpImage = DBImageModel(imageName: "SignUpImage", bundle: .module)
}
