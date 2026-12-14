//
//  CourseID.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// The courses of the programming school, in display order.
public enum CourseID: String, CaseIterable, Codable, Hashable, Sendable, Identifiable {
    case programmingFoundations
    case mobileDevelopment
    case backendDevelopment
    case dataScience
    case dataEngineering
    case aiAndMachineLearning

    public var id: Self { self }
}
