//
//  SchoolRouter.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 14/12/26.
//

import Observation

/// The router of the programming school: courses, their path, a lesson and its exercise.
@MainActor
@Observable
final class SchoolRouter {
    var path: [SchoolRoute] = []

    var current: SchoolRoute? { path.last }

    func push(_ route: SchoolRoute) {
        guard current != route else { return }
        path.append(route)
    }

    func pop() {
        _ = path.popLast()
    }

    func popToRoot() {
        path.removeAll()
    }

    /// Returns from a lesson or its exercise to the path of the course.
    func popToCourse() {
        while let route = path.last {
            if case .course = route { return }
            path.removeLast()
        }
    }
}
