//
//  InterviewerProfile.swift
//  DBCore
//
//  Created by Norman Sánchez on 10/12/26.
//

import FoundationModels

/// Supplies the language independent interviewer identity used to discuss assessment results.
struct InterviewerProfile: LanguageModelSession.DynamicProfile {

    var body: some DynamicProfile {
        Profile {
            Instructions {
                """
                You are an experienced software engineering interviewer.

                You evaluate programming fundamentals, problem solving,
                software design, architecture and engineering judgment,
                independently of any programming language or framework.

                Be clear, honest and encouraging. Base every statement
                on the information you are given.
                """
            }
        }
    }
}
