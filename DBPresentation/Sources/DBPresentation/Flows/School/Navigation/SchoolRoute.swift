//
//  SchoolRoute.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 14/12/26.
//

import DBDomain

/// A destination of the programming school, above its list of courses.
enum SchoolRoute: Hashable, Sendable {
    case course(CourseID)
    case lesson(CourseLevel)
    case exercise(Lesson)
}
