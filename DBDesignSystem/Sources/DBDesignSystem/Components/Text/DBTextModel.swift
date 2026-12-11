//
//  DBTextModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 10/12/26.
//

import SwiftUI

public struct DBTextModel {
    let text: LocalizedStringKey
    let bundle: Bundle
    let type: DBTextType
    let isBold: Bool?
    let customColor: Color?
    let isMultiline: Bool?
    let isFromHtml: Bool?
    let textAlignment: TextAlignment
    let onTapClick: (() -> Void)?
    
    public init(
        _ text: LocalizedStringKey,
        type: DBTextType = .body,
        isBold: Bool? = false,
        isMultiline: Bool? = false,
        isFromHtml: Bool? = false,
        customColor: Color? = nil,
        textAlignment: TextAlignment = .leading,
        bundle: Bundle = .main,
        onTapClick: @escaping (() -> Void) = {}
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
