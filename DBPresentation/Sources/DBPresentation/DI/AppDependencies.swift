//
//  AppDependencies.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI

@MainActor
public struct AppDependencies {
    public let splashIcon: Image
    public let splashDuration: Duration

    public init(
        splashIcon: Image,
        splashDuration: Duration = .seconds(2)
    ) {
        self.splashIcon = splashIcon
        self.splashDuration = splashDuration
    }
}
