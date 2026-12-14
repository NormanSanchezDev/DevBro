//
//  TeacherSceneElement.swift
//  DBCore
//
//  Created by Norman Sánchez on 14/12/26.
//

import FoundationModels

/// One drawing of a lesson scene with the few words that go under it.
///
/// ## Example
///
/// ```swift
/// let element = TeacherSceneElement(symbol: .box, caption: "A box with a name")
/// ```
@Generable
public struct TeacherSceneElement: Sendable {
    /// The drawing.
    @Guide(description: "The drawing that best shows this part of the story.")
    public let symbol: TeacherSymbol
    /// The words under the drawing.
    @Guide(description: "At most five simple words about this drawing.")
    public let caption: String

    /// Creates one element of a scene.
    ///
    /// - Parameters:
    ///   - symbol: The drawing.
    ///   - caption: The words under it.
    public init(symbol: TeacherSymbol, caption: String) {
        self.symbol = symbol
        self.caption = caption
    }
}
