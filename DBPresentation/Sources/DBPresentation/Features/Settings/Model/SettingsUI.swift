//
//  SettingsUI.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 13/12/26.
//

import DBDesignSystem

struct SettingsUI {
    let header = DBHeaderModel(title: "settings_title", subtitle: "settings_summary", bundle: .module)
    let signOutButton = DBButtonModel(title: "auth_sign_out", type: .tertiary, bundle: .module)
    let forgetButton = DBButtonModel(title: "settings_forget", type: .secondary, bundle: .module)
    let forgetPopup = DBPopupModel(
        title: "settings_forget_title",
        message: "settings_forget_message",
        confirmTitle: "settings_forget_confirm",
        cancelTitle: "flow_cancel",
        bundle: .module
    )
}
