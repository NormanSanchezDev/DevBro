import SwiftUI

public struct DBButtonModel {
    public let title: LocalizedStringKey
    public let type: DBButtonType
    public let systemImage: String?
    public let bundle: Bundle?

    public init(
        title: LocalizedStringKey,
        type: DBButtonType = .primary,
        systemImage: String? = nil,
        bundle: Bundle? = nil
    ) {
        self.title = title
        self.type = type
        self.systemImage = systemImage
        self.bundle = bundle
    }
}
