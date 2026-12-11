//
//  DBTextModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 10/12/26.
//

import SwiftUI
/// Configures styled text, localization, and an optional whole-label action.
public struct DBTextModel {
    let text: LocalizedStringKey
    let bundle: Bundle?
    let type: DBTextType
    let isBold: Bool?
    let customColor: Color?
    let isMultiline: Bool?
    let isFromHtml: Bool?
    let textAlignment: TextAlignment
    let onTapClick: (() -> Void)?
    
    /// Configures text and an optional whole-label button action.
    ///
    /// Pass `nil` for `isMultiline` to inherit the surrounding line limit,
    /// or for `isFromHtml` to detect supported markup in localized strings.
    /// An explicit action takes precedence over inline link activation.
    public init(
        _ text: LocalizedStringKey,
        type: DBTextType = .body,
        isBold: Bool? = false,
        isMultiline: Bool? = nil,
        isFromHtml: Bool? = nil,
        customColor: Color? = nil,
        textAlignment: TextAlignment = .leading,
        bundle: Bundle? = nil,
        onTapClick: (() -> Void)? = nil
    ) {
        self.text = text
        self.bundle = bundle
        self.isBold = isBold
        self.customColor = customColor
        self.isFromHtml = isFromHtml
        self.isMultiline = isMultiline
        self.onTapClick = onTapClick
        self.textAlignment = textAlignment
        self.type = type
    }
}
