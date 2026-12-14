//
//  ExerciseBuilder.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// Samples an exercise from the verified pool of a level, so each visit is different while
/// the right answers stay the ones of the curriculum.
public enum ExerciseBuilder {
    public static func exercise(
        from blueprint: ExerciseBlueprint,
        using generator: inout some RandomNumberGenerator
    ) -> Exercise {
        switch blueprint {
        case .order(let steps, let sample):
            return order(steps, sample: sample, using: &generator)
        case .classify(let categories, let items, let sample):
            return .classify(
                categories: categories,
                items: classify(items, into: categories, sample: sample, using: &generator)
            )
        case .choice(let questions, let sample):
            return .choice(questions: questions.shuffled(using: &generator).prefix(sample).map { question in
                ChoiceQuestion(
                    id: question.id,
                    prompt: question.prompt,
                    options: question.options.shuffled(using: &generator),
                    correctOptionID: question.correctOptionID
                )
            })
        }
    }

    /// Keeps the relative order of the sampled steps and never presents them already solved.
    private static func order(
        _ steps: [ExercisePiece],
        sample: Int,
        using generator: inout some RandomNumberGenerator
    ) -> Exercise {
        let chosen = steps.indices.shuffled(using: &generator).prefix(sample).sorted().map { steps[$0] }
        var presented = chosen.shuffled(using: &generator)
        if presented == chosen, presented.count > 1 {
            presented.append(presented.removeFirst())
        }
        return .order(steps: presented, solution: chosen.map(\.id))
    }

    /// Takes one item of every category first, so no category is left empty.
    private static func classify(
        _ items: [ClassifiableItem],
        into categories: [ExercisePiece],
        sample: Int,
        using generator: inout some RandomNumberGenerator
    ) -> [ClassifiableItem] {
        let shuffled = items.shuffled(using: &generator)
        let required = categories.compactMap { category in shuffled.first { $0.categoryID == category.id } }
        let rest = shuffled.filter { !required.contains($0) }.prefix(max(0, sample - required.count))
        return (required + rest).shuffled(using: &generator)
    }
}
