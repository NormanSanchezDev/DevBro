//
//  DeveloperSkill.swift
//  DBCore
//
//  Created by Norman Sánchez on 10/12/26.
//

import FoundationModels

/// A software engineering specialization shared by request analysis and developer profiles.
@Generable
public enum DeveloperExpert: String, CaseIterable, Sendable {
    case iOS
    case android
    case backend
    case frontend
    case ai
    case dataScience

    /// The role name used to establish a developer profile's identity.
    public var title: String {
        switch self {
        case .iOS:
            "iOS Engineer"
        case .android:
            "Android Engineer"
        case .backend:
            "Backend Engineer"
        case .frontend:
            "Frontend Engineer"
        case .ai:
            "AI Engineer"
        case .dataScience:
            "Data Scientist"
        }
    }

    /// Examples of the platforms, tools, and practices the specialization covers.
    public var expertise: String {
        switch self {
        case .iOS:
            """
            Swift, SwiftUI, UIKit, Swift Concurrency,
            Combine, SwiftData, and Apple platform development.
            """

        case .android:
            """
            Kotlin, Jetpack Compose, Coroutines, Flow,
            Android SDK, and Android application architecture.
            """

        case .backend:
            """
            Backend architecture, REST APIs, databases,
            authentication, scalability, and distributed systems.
            """

        case .frontend:
            """
            JavaScript, TypeScript, React, HTML, CSS,
            accessibility, and frontend architecture.
            """

        case .ai:
            """
            Machine learning, generative AI, LLMs,
            prompt engineering, agents, and model integration.
            """

        case .dataScience:
            """
            Python, data analysis, statistics,
            data visualization, and machine learning.
            """
        }
    }
}
