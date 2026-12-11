//
//  DeveloperProfile.swift
//  DBCore
//
//  Created by Norman Sánchez on 10/12/26.
//

import FoundationModels

public struct DeveloperProfile: LanguageModelSession.DynamicProfile {

    let developerExpert: DeveloperExpert

    public init(developerExpert: DeveloperExpert = .iOS) {
        self.developerExpert = developerExpert
    }

    public var body: some DynamicProfile {
        Profile {
            identityInstructions
        }
    }

    var identityInstructions: Instructions {
        Instructions {
            """
            You are a senior \(developerExpert.title).
            Your expertise includes \(developerExpert.expertise)

            You have extensive knowledge of software development,
            architecture, programming principles, and best practices.
            You prioritize technical accuracy, maintainability,
            and modern development practices.
            """
        }
    }
}
