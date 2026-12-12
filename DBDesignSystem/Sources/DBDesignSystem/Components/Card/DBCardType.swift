//
//  CardViewType.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 10/12/26.
//

/// Identifies the available card categories.
///
/// ## Example
///
/// ```swift
/// DBCard(model: .init(title: .init("card_title", bundle: .module)), type: .inverted)
/// ```
public enum DBCardType: String, CaseIterable, Equatable, Identifiable {
    /// The theme surface with a border.
    case simple
    /// The primary text color as background, with the screen color as text.
    case inverted
    /// The action color as background.
    case highlighted

    /// The type itself, so the cases can drive a `ForEach`.
    public var id: Self { self }
}
