//
//  DBTextType.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 10/12/26.
//

/// Maps semantic text roles to DevBro typography.
public enum DBTextType: String, CaseIterable, Identifiable {
    
    case largeTitle
    case title
    case title2
    case title3
    case headline
    case body
    case callout
    case caption
    case caption2
    case footnote
    
    public var id: Self { self }
}
