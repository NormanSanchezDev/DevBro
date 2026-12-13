//
//  DBCodeVisualizerPart.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 12/12/26.
//

/// The parts of a ``DBCodeVisualizer`` that a spotlight can highlight.
///
/// ## Example
///
/// ```swift
/// content.dbSpotlight(target: DBCodeVisualizerPart.copyButton, tip: tip) {}
/// ```
public enum DBCodeVisualizerPart: Hashable, Sendable {
    /// The button that copies or shares the snippet.
    case copyButton
}
