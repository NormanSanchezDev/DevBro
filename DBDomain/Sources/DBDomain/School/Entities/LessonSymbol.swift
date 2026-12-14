//
//  LessonSymbol.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// The closed set of drawings a lesson scene is composed with.
public enum LessonSymbol: String, CaseIterable, Hashable, Sendable {
    case robot, computer, phone, server, database, box, recipe, house, school, book
    case lightbulb, key, lock, map, road, toy, ball, apple, cake, car
    case letter, chart, magnifier, brain, star, friend, clock, pipe, shop, broom
}
