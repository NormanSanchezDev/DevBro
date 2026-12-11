//
//  DBButtonCardModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI

public struct DBButtonCardModel {
    let title: LocalizedStringKey
    let subtitle: LocalizedStringKey
    let variant: DBButtonCardVariant
    public let checkState: DBCheckState?
    let bundle: Bundle?

    public init(
        title: LocalizedStringKey,
        subtitle: LocalizedStringKey,
        variant: DBButtonCardVariant = .standard,
        checkState: DBCheckState? = nil,
        bundle: Bundle? = nil
    ) {
        self.title = title
        self.subtitle = subtitle
        self.variant = variant
        self.checkState = checkState
        self.bundle = bundle
    }
}
