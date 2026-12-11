//
//  DesignStyle.swift
//  DBCore
//
//  Created by Norman Sánchez on 10/12/26.
//

import FoundationModels

@Generable
public enum DesignStyle: String, CaseIterable {
    case HumanDesignGuidelines
    case MaterialDesign
    case CuppertinoDesign
    case WebDesign
    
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
