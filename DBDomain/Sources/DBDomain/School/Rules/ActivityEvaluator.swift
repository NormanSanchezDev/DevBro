//
//  ActivityEvaluator.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// Corrects lesson activities against their verified solutions.
public enum ActivityEvaluator {
    /// Blocks are compared by the code they produce, so two blocks with the same text are
    /// interchangeable. A response of the wrong shape is incorrect.
    public static func evaluate(_ response: ActivityResponse, for activity: LessonActivity) -> ActivityResult {
        switch (activity.interaction, response) {
        case (.choice(let options, let correctID), .choice(let chosen)):
            let option = options.first { $0.id == chosen }
            let isCorrect = chosen == correctID
            return ActivityResult(
                isCorrect: isCorrect,
                feedback: isCorrect ? activity.explanation : option?.feedback ?? ""
            )
        case (.arrange(_, let slots, let blocks), .arrange(let placements)):
            let text = Dictionary(blocks.map { ($0.id, $0.text) }) { first, _ in first }
            let wrong = slots.filter { slot in
                placements[slot.id].flatMap { text[$0] } != text[slot.answerID]
            }
            return ActivityResult(
                isCorrect: wrong.isEmpty,
                feedback: wrong.first?.feedback ?? activity.explanation,
                wrongSlotIDs: Set(wrong.map(\.id))
            )
        default:
            return ActivityResult(isCorrect: false, feedback: "")
        }
    }

    /// The template of an arrangement with the placed blocks, leaving ``LessonActivity/blank``
    /// in the empty slots. Other activities return their code with the chosen option filled in.
    public static func code(of activity: LessonActivity, with response: ActivityResponse?) -> String? {
        switch activity.interaction {
        case .arrange(let template, let slots, let blocks):
            let placements: [String: String] = if case .arrange(let value) = response { value } else { [:] }
            return slots.reduce(template) { code, slot in
                let block = blocks.first { $0.id == placements[slot.id] }
                return code.replacingPlaceholder(slot.id, with: block?.text ?? LessonActivity.blank)
            }
        case .choice(let options, _):
            guard case .choice(let chosen) = response,
                  let option = options.first(where: { $0.id == chosen }) else { return activity.code }
            return activity.code?.replacing(LessonActivity.blank, with: option.text)
        }
    }
}

private extension String {
    func replacingPlaceholder(_ id: String, with text: String) -> String {
        replacing("{\(id)}", with: text)
    }
}
