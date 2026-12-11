//
//  CardViewType.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 10/12/26.
//

/// Identifies the available card categories.
public enum DBCardType: String, CaseIterable, Equatable, Identifiable {
    case simple
    case inverted
    case highlighted
    
    public var id: Self { self }
}
