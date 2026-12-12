//
//  DBTextModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 10/12/26.
//

import SwiftUI
/// Configures styled text, localization, and an optional whole-label action.
///
/// ## Example
///
/// ```swift
/// let title = DBTextModel("main_title", type: .title, isBold: true, bundle: .module)
/// let caption = DBTextModel(
///     "main_caption",
///     type: .caption,
///     isMultiline: false,
///     customColor: .secondary,
///     textAlignment: .center,
///     bundle: .module
/// )
/// ```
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
    ///
    /// - Parameters:
    ///   - text: The localization key.
    ///   - type: The semantic role, which selects the typography.
    ///   - isBold: Whether the whole label is bold.
    ///   - isMultiline: `true` removes the line limit, `false` keeps one line and
    ///     `nil` inherits the surrounding limit.
    ///   - isFromHtml: `true` parses the localized string as inline markup, `false`
    ///     never parses it and `nil` parses it when it contains a supported tag.
    ///   - customColor: A color that replaces the theme's primary text color.
    ///   - textAlignment: The alignment of wrapped lines.
    ///   - bundle: The bundle that owns the key. `nil` uses the design system bundle.
    ///   - onTapClick: An action that turns the whole label into a button.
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

    func tinted(_ color: Color) -> DBTextModel {
        DBTextModel(
            text,
            type: type,
            isBold: isBold,
            isMultiline: isMultiline,
            isFromHtml: isFromHtml,
            customColor: customColor ?? color,
            textAlignment: textAlignment,
            bundle: bundle,
            onTapClick: onTapClick
        )
    }
}
