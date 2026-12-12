//
//  ProgrammingExperienceArtwork.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI

/// Figma coordinates of the illustration on the programming experience screen.
///
/// These place art inside one composition, so they are not design system spacings.
/// Values are points on a canvas `canvasWidth` wide and are multiplied by the screen scale.
enum ProgrammingExperienceArtwork {
    static let canvasWidth: CGFloat = 402
    static let maximumContentWidth: CGFloat = 480

    static let bubbleMaximumWidth: CGFloat = 287
    static let bubbleSideAllowance: CGFloat = 60
    static let bubbleCapInsets = EdgeInsets(top: 24, leading: 24, bottom: 46, trailing: 24)
    static let bubbleOverlap: CGFloat = 37

    static let height: CGFloat = 238
    static let cloudSize = CGSize(width: 155, height: 86)
    static let cloudOrigin = CGPoint(x: 162, y: 59)

    /// The visible part of the mascot: the square source is cropped at the screen edge.
    static let mascotWindowWidth: CGFloat = 213
    static let mascotWindowOrigin: CGFloat = 189
    static let mascotImageSize = CGSize(width: 338.6, height: 339.2)
    static let mascotImageOffset: CGFloat = -45.6
}
