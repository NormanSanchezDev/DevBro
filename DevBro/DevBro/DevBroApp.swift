//
//  DevBroApp.swift
//  DevBro
//
//  Created by Norman Sánchez on 10/12/26.
//

import SwiftUI
import SwiftData
import DBPresentation

@main
struct DevBroApp: App {
    
    private let dependencies: AppDependencies
    
    init() {
        self.dependencies = .init(splashIcon: Image("AppIcon", bundle: .main))
    }
    
    var body: some Scene {
        WindowGroup {
            RootView(dependencies: dependencies)
        }
    }
}
