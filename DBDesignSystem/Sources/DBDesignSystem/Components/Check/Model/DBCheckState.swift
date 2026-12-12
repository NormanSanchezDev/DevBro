//
//  DBCheckState.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 11/12/26.
//

/// Describes whether a check is selected, unselected, or unavailable.
///
/// ## Example
///
/// ```swift
/// let state: DBCheckState = isSelected ? .checked : .unchecked
/// ```
public enum DBCheckState: Equatable, Sendable {
    /// Selected.
    case checked
    /// Not selected.
    case unchecked
    /// Unavailable. The owning control ignores presses.
    case disabled
}
