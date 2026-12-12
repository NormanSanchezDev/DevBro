import SwiftUI

public struct DBInputModel {
    public enum Kind { case email, password, newPassword }

    let title: LocalizedStringKey
    let kind: Kind
    let bundle: Bundle?

    public init(title: LocalizedStringKey, kind: Kind, bundle: Bundle? = nil) {
        self.title = title
        self.kind = kind
        self.bundle = bundle
    }
}
