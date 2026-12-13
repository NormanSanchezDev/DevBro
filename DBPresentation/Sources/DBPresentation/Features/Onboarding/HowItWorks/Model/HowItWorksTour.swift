//
//  HowItWorksTour.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 12/12/26.
//

/// The progress of the guided tour over the beginner screen.
enum HowItWorksTour: Equatable {
    case introduction
    case showing(HowItWorksStep)
    case finished
}
