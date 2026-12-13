//
//  DBGoogleButtonModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI

/// Configures the label of a ``DBGoogleButton``.
///
/// Google allows "Sign in with Google", "Sign up with Google" and "Continue with Google",
/// translated to the app's language.
///
/// ## Example
///
/// ```swift
/// let model = DBGoogleButtonModel(title: "auth_google", bundle: .module)
/// ```
public struct DBGoogleButtonModel {
    let title: LocalizedStringKey
    let bundle: Bundle?

    /// Creates the button configuration.
    ///
    /// - Parameters:
    ///   - title: The localization key of the label.
    ///   - bundle: The bundle that owns the key. `nil` uses the design system bundle.
    public init(title: LocalizedStringKey, bundle: Bundle? = nil) {
        self.title = title
        self.bundle = bundle
    }
}
