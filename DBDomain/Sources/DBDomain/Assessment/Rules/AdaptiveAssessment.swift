//
//  AdaptiveAssessment.swift
//  DBDomain
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation

/// The deterministic strategy that orders questions and ends the assessment.
///
/// Each phase asks two questions per area. The first uses the phase's base difficulty and
/// the second goes one level up after a correct answer or one down after a wrong one.
/// The assessment can end early only between phases.
public enum AdaptiveAssessment {

    /// The phase that owns the question following `answeredCount` answers.
    public static func phase(after answeredCount: Int) -> AssessmentPhase {
        var remaining = answeredCount
        for phase in AssessmentPhase.allCases {
            if remaining < AssessmentRules.length(of: phase) { return phase }
            remaining -= AssessmentRules.length(of: phase)
        }
        return .engineeringJudgment
    }

    public static func isFinished(_ answers: [AssessmentAnswer]) -> Bool {
        switch answers.count {
        case AssessmentRules.maximumLength...:
            true
        case end(of: .foundations):
            answers.filter(\.isCorrect).count <= AssessmentRules.foundationsStopCorrect
        case end(of: .softwareDesign):
            ratioAboveIntroductory(answers) < AssessmentRules.designStopRatio
        case end(of: .advancedEngineering):
            !answers.contains { $0.isCorrect && $0.difficulty == .advanced }
        default:
            false
        }
    }

    /// The question to present, or `nil` when the assessment is finished.
    public static func nextQuestion(for session: AssessmentSession, in bank: QuestionBank) -> AssessmentQuestion? {
        guard !session.isFinished else { return nil }
        let count = session.answers.count
        let phase = phase(after: count)
        let areas = AssessmentRules.areas(in: phase)
        let offset = count - (end(of: phase) - AssessmentRules.length(of: phase))
        let area = areas[offset % areas.count]
        let base = AssessmentRules.baseDifficulty(of: phase)
        let target: QuestionDifficulty
        if offset < areas.count {
            target = base
        } else {
            target = session.answers[count - areas.count].isCorrect ? base.harder : base.easier
        }
        let used = Set(session.answers.map(\.questionID))
        let unused = bank.questions.filter { $0.area == area && !used.contains($0.id) }
        let closest = QuestionDifficulty.allCases.sorted {
            (abs($0.rawValue - target.rawValue), $0.rawValue) < (abs($1.rawValue - target.rawValue), $1.rawValue)
        }
        for difficulty in closest {
            let candidates = unused.filter { $0.difficulty == difficulty }.sorted { $0.id < $1.id }
            if !candidates.isEmpty {
                return candidates[Int(mix(session.seed, count) % UInt64(candidates.count))]
            }
        }
        return nil
    }

    private static func end(of phase: AssessmentPhase) -> Int {
        AssessmentPhase.allCases
            .filter { $0.rawValue <= phase.rawValue }
            .reduce(0) { $0 + AssessmentRules.length(of: $1) }
    }

    private static func ratioAboveIntroductory(_ answers: [AssessmentAnswer]) -> Double {
        let relevant = answers.filter { $0.difficulty > .introductory }
        guard !relevant.isEmpty else { return 0 }
        return Double(relevant.filter(\.isCorrect).count) / Double(relevant.count)
    }

    private static func mix(_ seed: UInt64, _ step: Int) -> UInt64 {
        var value = seed &+ (UInt64(step) &+ 1) &* 0x9E37_79B9_7F4A_7C15
        value = (value ^ (value >> 30)) &* 0xBF58_476D_1CE4_E5B9
        value = (value ^ (value >> 27)) &* 0x94D0_49BB_1331_11EB
        return value ^ (value >> 31)
    }
}
