//
//  SchoolCard.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 14/12/26.
//

import DBDesignSystem
import DBDomain
import SwiftUI

/// The courses offered by the school, in display order, each with its own artwork.
enum SchoolCard: CaseIterable, Identifiable {
    case programmingFoundations
    case mobileDevelopment
    case backendDevelopment
    case dataScience
    case dataEngineering
    case aiAndMachineLearning

    var id: Self { self }

    init(_ course: CourseID) {
        self = switch course {
        case .programmingFoundations: .programmingFoundations
        case .mobileDevelopment: .mobileDevelopment
        case .backendDevelopment: .backendDevelopment
        case .dataScience: .dataScience
        case .dataEngineering: .dataEngineering
        case .aiAndMachineLearning: .aiAndMachineLearning
        }
    }

    var course: CourseID {
        switch self {
        case .programmingFoundations: .programmingFoundations
        case .mobileDevelopment: .mobileDevelopment
        case .backendDevelopment: .backendDevelopment
        case .dataScience: .dataScience
        case .dataEngineering: .dataEngineering
        case .aiAndMachineLearning: .aiAndMachineLearning
        }
    }

    var title: LocalizedStringKey {
        switch self {
        case .programmingFoundations: "school.card.programming_foundations"
        case .mobileDevelopment: "school.card.mobile_development"
        case .backendDevelopment: "school.card.backend_development"
        case .dataScience: "school.card.data_science"
        case .dataEngineering: "school.card.data_engineering"
        case .aiAndMachineLearning: "school.card.ai_and_machine_learning"
        }
    }

    var artwork: DBCardArtwork {
        switch self {
        case .programmingFoundations:
            .init(tint: .indigo, symbols: ["curlybraces", "function", "arrow.triangle.branch"])
        case .mobileDevelopment:
            .init(tint: .teal, symbols: ["iphone", "applewatch", "hand.tap"])
        case .backendDevelopment:
            .init(tint: .forest, symbols: ["server.rack", "network", "lock.shield"])
        case .dataScience:
            .init(tint: .orange, symbols: ["chart.xyaxis.line", "chart.pie", "chart.bar"])
        case .dataEngineering:
            .init(tint: .blue, symbols: ["cylinder.split.1x2", "arrow.triangle.swap", "shippingbox"])
        case .aiAndMachineLearning:
            .init(tint: .magenta, symbols: ["brain", "sparkles", "point.3.connected.trianglepath.dotted"])
        }
    }

    var model: DBComplexCardModel {
        DBComplexCardModel(title: title, bundle: .module, artwork: artwork)
    }
}
