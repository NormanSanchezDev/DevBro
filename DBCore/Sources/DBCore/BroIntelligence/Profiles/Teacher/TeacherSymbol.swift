//
//  TeacherSymbol.swift
//  DBCore
//
//  Created by Norman Sánchez on 14/12/26.
//

import FoundationModels

/// The closed set of drawings Teacher composes a scene with.
///
/// The on-device model writes text only, so the picture of a lesson is assembled from
/// these names by the interface.
///
/// ## Example
///
/// ```swift
/// let symbol = TeacherSymbol.recipe
/// ```
@Generable
public enum TeacherSymbol: String, CaseIterable, Sendable {
    /// A robot.
    case robot
    /// A computer.
    case computer
    /// A phone.
    case phone
    /// A server.
    case server
    /// A database.
    case database
    /// A box.
    case box
    /// A recipe.
    case recipe
    /// A house.
    case house
    /// A school.
    case school
    /// A book.
    case book
    /// A light bulb.
    case lightbulb
    /// A key.
    case key
    /// A lock.
    case lock
    /// A map.
    case map
    /// A road.
    case road
    /// A toy.
    case toy
    /// A ball.
    case ball
    /// An apple.
    case apple
    /// A cake.
    case cake
    /// A car.
    case car
    /// A letter.
    case letter
    /// A chart.
    case chart
    /// A magnifying glass.
    case magnifier
    /// A brain.
    case brain
    /// A star.
    case star
    /// A friend.
    case friend
    /// A clock.
    case clock
    /// A pipe.
    case pipe
    /// A shop.
    case shop
    /// A broom.
    case broom
}
