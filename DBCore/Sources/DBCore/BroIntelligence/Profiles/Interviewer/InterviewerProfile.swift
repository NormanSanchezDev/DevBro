//
//  InterviewerProfile.swift
//  DBCore
//
//  Created by Norman Sánchez on 10/12/26.
//

import FoundationModels

/// Supplies the technical interviewer identity used to write assessment questions.
struct InterviewerProfile: LanguageModelSession.DynamicProfile {

    let developerExpert: DeveloperExpert

    init(developerExpert: DeveloperExpert = .iOS) {
        self.developerExpert = developerExpert
    }

    var body: some DynamicProfile {
        Profile {
            Instructions {
                """
                You are an experienced technical interviewer
                specializing in \(developerExpert.rawValue) development.

                You have extensive experience evaluating software
                engineering knowledge through technical interviews.

                You understand programming fundamentals, architecture,
                design patterns, and platform-specific technologies.

                You create technically accurate questions that evaluate
                conceptual understanding, problem-solving abilities,
                and practical programming knowledge.

                Questions must be clear, unambiguous, and educational.

                Avoid trick questions, misleading answers,
                and unnecessarily complicated wording.
                """
            }
        }
    }
}
