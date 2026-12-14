//
//  DBLearningPathModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 14/12/26.
//

/// The points, color and selection of a ``DBLearningPath``.
///
/// ## Example
///
/// ```swift
/// let model = DBLearningPathModel(
///     nodes: [.init(id: "level-1", title: "Variables", state: .current)],
///     tint: .indigo,
///     onSelect: { id in print(id) }
/// )
/// ```
public struct DBLearningPathModel {
    let nodes: [DBLearningPathNode]
    let tint: DBArtworkTint
    let onSelect: (String) -> Void

    /// Creates the content of a path.
    ///
    /// - Parameters:
    ///   - nodes: The points from first to last.
    ///   - tint: The color of the completed and current points.
    ///   - onSelect: Runs with the identifier of an open point when it is pressed.
    public init(nodes: [DBLearningPathNode], tint: DBArtworkTint, onSelect: @escaping (String) -> Void) {
        self.nodes = nodes
        self.tint = tint
        self.onSelect = onSelect
    }
}
