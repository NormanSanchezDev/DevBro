//
//  LessonGuide.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// The reviewed content of a level: what is read, what is observed and what is practiced.
public struct LessonGuide: Hashable, Sendable, Decodable {
    public let definition: [String]
    public let analogy: String?
    public let concepts: [LessonConcept]
    public let examples: [CodeExample]
    /// A short question asked during the explanation. It does not decide the level.
    public let check: LessonActivity?
    /// The activities that have to be solved to complete the level.
    public let challenges: [LessonActivity]
    public let summary: [String]

    public init(
        definition: [String],
        analogy: String? = nil,
        concepts: [LessonConcept] = [],
        examples: [CodeExample] = [],
        check: LessonActivity? = nil,
        challenges: [LessonActivity],
        summary: [String]
    ) {
        self.definition = definition
        self.analogy = analogy
        self.concepts = concepts
        self.examples = examples
        self.check = check
        self.challenges = challenges
        self.summary = summary
    }

    /// Whether every activity can be solved and every traced line exists.
    public var isConsistent: Bool {
        let activities = challenges + [check].compactMap { $0 }
        return !definition.isEmpty && !challenges.isEmpty
            && Set(activities.map(\.id)).count == activities.count
            && activities.allSatisfy(\.isSolvable)
            && examples.allSatisfy(\.isTraceable)
    }
}
