//
//  EnvironmentValues+Intro.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI

extension EnvironmentValues {
    /// Whether the launch splash has left the screen.
    ///
    /// Screens under the splash appear while it still covers them, so entrance animations keyed to `onAppear`
    /// would play unseen. Key them to this value instead.
    @Entry var isIntroFinished = true
}
