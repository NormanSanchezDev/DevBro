//
//  TutorialTour.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 12/12/26.
//

/// The progress of the guided tour over the tutorial screen.
enum TutorialTour: Equatable {
    case introduction
    case showing(TutorialStep)
    case finished
}
