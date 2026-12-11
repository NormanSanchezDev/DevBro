//
//  DBCheckState.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 11/12/26.
//

/// Describes whether a check is selected, unselected, or unavailable.
public enum DBCheckState: Equatable, Sendable {
    case checked
    case unchecked
    case disabled
}
