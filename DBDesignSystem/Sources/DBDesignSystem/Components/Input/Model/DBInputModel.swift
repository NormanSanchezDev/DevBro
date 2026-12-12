import SwiftUI

/// Configures the label and behavior of a ``DBInput``.
///
/// ## Example
///
/// ```swift
/// let model = DBInputModel(title: "password", kind: .newPassword, bundle: .module)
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

    /// Creates the field configuration.
    ///
    /// - Parameters:
    ///   - title: The localization key used as label and placeholder.
    ///   - kind: The kind of value the field collects.
    ///   - bundle: The bundle that owns the key. `nil` uses the main bundle.
    public init(title: LocalizedStringKey, kind: Kind, bundle: Bundle? = nil) {
        self.title = title
        self.kind = kind
        self.bundle = bundle
    }
}
