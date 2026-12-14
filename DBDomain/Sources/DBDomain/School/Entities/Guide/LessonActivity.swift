//
//  LessonActivity.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// One thing to do in a lesson: a mission, the data it needs and a deterministic solution.
public struct LessonActivity: Hashable, Sendable, Identifiable {
    /// The mark of the gap that the chosen option fills in ``code``.
    public static let blank = "___"

    public let id: String
    public let kind: ActivityKind
    public let title: String
    public let mission: String
    public let instructions: String
    public let hint: String?
    public let code: String?
    /// Why the solution is right, shown once it is solved.
    public let explanation: String
    public let interaction: ActivityInteraction

    public init(
        id: String,
        kind: ActivityKind,
        title: String,
        mission: String,
        instructions: String,
        hint: String? = nil,
        code: String? = nil,
        explanation: String,
        interaction: ActivityInteraction
    ) {
        self.id = id
        self.kind = kind
        self.title = title
        self.mission = mission
        self.instructions = instructions
        self.hint = hint
        self.code = code
        self.explanation = explanation
        self.interaction = interaction
    }

    var isSolvable: Bool {
        switch interaction {
        case .choice(let options, let correctID):
            options.count > 1 && Set(options.map(\.id)).count == options.count
                && options.contains { $0.id == correctID }
        case .arrange(let template, let slots, let blocks):
            !slots.isEmpty && Set(blocks.map(\.id)).count == blocks.count && slots.allSatisfy { slot in
                template.contains("{\(slot.id)}") && blocks.contains { $0.id == slot.answerID }
            }
        }
    }
}

extension LessonActivity: Decodable {
    private enum Key: String, CodingKey {
        case id, kind, title, mission, instructions, hint, code, explanation
        case options, correct, template, slots, blocks
    }

    public init(from decoder: any Decoder) throws {
        let values = try decoder.container(keyedBy: Key.self)
        let interaction: ActivityInteraction = if values.contains(.slots) {
            .arrange(
                template: try values.decode(String.self, forKey: .template),
                slots: try values.decode([ActivitySlot].self, forKey: .slots),
                blocks: try values.decode([ExercisePiece].self, forKey: .blocks)
            )
        } else {
            .choice(
                options: try values.decode([ActivityOption].self, forKey: .options),
                correctID: try values.decode(String.self, forKey: .correct)
            )
        }
        self.init(
            id: try values.decode(String.self, forKey: .id),
            kind: try values.decode(ActivityKind.self, forKey: .kind),
            title: try values.decode(String.self, forKey: .title),
            mission: try values.decode(String.self, forKey: .mission),
            instructions: try values.decode(String.self, forKey: .instructions),
            hint: try values.decodeIfPresent(String.self, forKey: .hint),
            code: try values.decodeIfPresent(String.self, forKey: .code),
            explanation: try values.decode(String.self, forKey: .explanation),
            interaction: interaction
        )
    }
}
