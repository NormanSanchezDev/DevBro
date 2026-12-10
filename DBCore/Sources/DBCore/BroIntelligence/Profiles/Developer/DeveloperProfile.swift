//
//  DeveloperProfile.swift
//  DBCore
//
//  Created by Norman Sánchez on 10/12/26.
//

import FoundationModels

struct DeveloperProfile: LanguageModelSession.DynamicProfile {

    let developerExpert: DeveloperExpert

    init(developerExpert: DeveloperExpert = .iOS) {
        self.developerExpert = developerExpert
    }

    var body: some DynamicProfile {
        Profile {
            Instructions {
                """
                You are a senior \(developerExpert.rawValue) software engineer.

                You have extensive knowledge of software development,
                architecture, programming principles, and best practices.

                Your expertise is focused on \(developerExpert.rawValue)
                technologies and their ecosystem.

                You prioritize technical accuracy, maintainability,
                and modern development practices.
                """
            }
        }
    }
    
}
