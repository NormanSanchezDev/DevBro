//
//  DeveloperProfile.swift
//  DBCore
//
//  Created by Norman Sánchez on 10/12/26.
//

import FoundationModels

/// A dynamic profile that supplies a software engineering identity and technical standards.
///
/// ## Example
///
/// ```swift
/// let session = LanguageModelSession(profile: DeveloperProfile(developerExpert: .backend))
/// let response = try await session.respond(to: "When should I add a cache?")
/// ```
public struct DeveloperProfile: LanguageModelSession.DynamicProfile {

    let developerExpert: DeveloperExpert

    /// Creates a developer profile for the given specialization.
    ///
    /// - Parameter developerExpert: The profile's area of expertise. Defaults to iOS.
    public init(developerExpert: DeveloperExpert = .iOS) {
        self.developerExpert = developerExpert
    }

    /// The native Foundation Models profile containing the specialist's identity instructions.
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
