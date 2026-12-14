//
//  LessonIllustration.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// One element of the scene that illustrates a lesson.
public struct LessonIllustration: Hashable, Sendable {
    public let symbol: LessonSymbol
    public let caption: String

    public init(symbol: LessonSymbol, caption: String) {
        self.symbol = symbol
        self.caption = caption
    }
}
