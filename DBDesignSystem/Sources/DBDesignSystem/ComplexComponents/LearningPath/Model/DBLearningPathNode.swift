//
//  DBLearningPathNode.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 14/12/26.
//

/// One point of a ``DBLearningPath``.
///
/// ## Example
///
/// ```swift
/// let node = DBLearningPathNode(id: "level-1", title: "Variables", state: .current)
/// ```
public struct DBLearningPathNode: Identifiable, Hashable, Sendable {
    /// Where a point stands.
    ///
    /// ## Example
    ///
    /// ```swift
    /// let state = DBLearningPathNode.State.locked
    /// ```
    public enum State: CaseIterable, Sendable {
        /// Already done, marked with a check.
        case completed
        /// The next one to do.
        case current
        /// Not open yet. It cannot be pressed.
        case locked
    }

    /// The identifier reported when the point is pressed.
    public let id: String
    /// The text under the point. It is shown as written, without localization.
    public let title: String
    /// Where the point stands.
    public let state: State

    /// Creates a point.
    ///
    /// - Parameters:
    ///   - id: The identifier reported when the point is pressed.
    ///   - title: The text under the point, already in the person's language.
    ///   - state: Where the point stands.
    public init(id: String, title: String, state: State) {
        self.id = id
        self.title = title
        self.state = state
    }
}
