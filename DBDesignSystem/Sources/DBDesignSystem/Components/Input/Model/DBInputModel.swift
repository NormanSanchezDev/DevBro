//
//  DBInputModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 10/12/26.
//

import SwiftUI

/// Configures the label, behavior and error of a ``DBInput``.
///
/// ## Example
///
/// ```swift
/// let model = DBInputModel(title: "password", kind: .newPassword, bundle: .module)
/// let invalid = model.showing(error: "password_mismatch")
/// ```
public struct DBInputModel {
    /// The kind of value the field collects.
    public enum Kind {
        /// An email address, with the email keyboard and no autocorrection.
        case email
        /// An existing password, hidden and offered by autofill.
        case password
        /// A new password, hidden, so the system can suggest a strong one.
        case newPassword
    }

    let title: LocalizedStringKey
    let kind: Kind
    let bundle: Bundle?
    let errorMessage: LocalizedStringKey?

    /// Creates the field configuration.
    ///
    /// - Parameters:
    ///   - title: The localization key used as label and placeholder.
    ///   - kind: The kind of value the field collects.
    ///   - bundle: The bundle that owns the title and the error. `nil` uses the main bundle.
    ///   - errorMessage: The localization key of what is wrong with the value, if anything.
    public init(title: LocalizedStringKey, kind: Kind, bundle: Bundle? = nil, errorMessage: LocalizedStringKey? = nil) {
        self.title = title
        self.kind = kind
        self.bundle = bundle
        self.errorMessage = errorMessage
    }

    /// Returns the same field with another error.
    ///
    /// - Parameter error: The localization key of the error, or `nil` for a valid field.
    /// - Returns: A copy that shows the error under the field and marks its border.
    public func showing(error: LocalizedStringKey?) -> DBInputModel {
        DBInputModel(title: title, kind: kind, bundle: bundle, errorMessage: error)
    }
}
