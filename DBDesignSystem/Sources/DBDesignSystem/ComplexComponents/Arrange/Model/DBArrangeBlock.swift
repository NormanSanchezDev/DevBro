//
//  DBArrangeBlock.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 14/12/26.
//

/// A piece of code waiting to be placed on a ``DBArrangeBoard``.
///
/// ## Example
///
/// ```swift
/// let block = DBArrangeBlock(id: "increment", text: "i++")
/// ```
public struct DBArrangeBlock: Identifiable, Hashable, Sendable {
    public let id: String
    let text: String

    /// Creates a block.
    ///
    /// - Parameters:
    ///   - id: The identifier reported by the board.
    ///   - text: The code shown on the block.
    public init(id: String, text: String) {
        self.id = id
        self.text = text
    }
}
