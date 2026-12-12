//
//  DBTextType.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 10/12/26.
//

/// Maps semantic text roles to DevBro typography.
///
/// Several roles share a style because the design system has fewer steps than SwiftUI.
///
/// ## Example
///
/// ```swift
/// ForEach(DBTextType.allCases) { type in
///     DBText(model: .init("main_title", type: type, bundle: .module))
/// }
/// ```
public enum DBTextType: String, CaseIterable, Identifiable {

    /// Cover headlines, using ``DBTypography/display``.
    case largeTitle
    /// Screen titles, using ``DBTypography/title``.
    case title
    /// Section headings, using ``DBTypography/subtitle``.
    case title2
    /// Section headings, using ``DBTypography/subtitle``.
    case title3
    /// Emphasized lines, using ``DBTypography/subtitle``.
    case headline
    /// Running text, using ``DBTypography/body``.
    case body
    /// Running text, using ``DBTypography/body``.
    case callout
    /// Small labels, using ``DBTypography/label``.
    case caption
    /// Metadata, using ``DBTypography/data``.
    case caption2
    /// Small labels, using ``DBTypography/label``.
    case footnote

    /// The role itself, so the cases can drive a `ForEach`.
    public var id: Self { self }
}
