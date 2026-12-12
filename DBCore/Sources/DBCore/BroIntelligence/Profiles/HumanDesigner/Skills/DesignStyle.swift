//
//  DesignStyle.swift
//  DBCore
//
//  Created by Norman Sánchez on 10/12/26.
//

import FoundationModels

/// The design language that ``DesignTool`` is asked to follow.
///
/// ## Example
///
/// ```swift
/// let titles = DesignStyle.allCases.map(\.title)
/// ```
@Generable
public enum DesignStyle: String, CaseIterable {
    /// Apple's Human Interface Guidelines.
    case HumanDesignGuidelines
    /// Google's Material Design.
    case MaterialDesign
    /// The Cupertino widget style.
    case CuppertinoDesign
    /// Design for the web.
    case WebDesign

    /// The human-readable name of the style.
    public var title: String {
        switch self {
        case .HumanDesignGuidelines:
            "Human Design Guidelines"
        case .MaterialDesign:
            "Material Design"
        case .CuppertinoDesign:
            "Cuppertino Design"
        case .WebDesign:
            "Web Design"
        }
    }
}
