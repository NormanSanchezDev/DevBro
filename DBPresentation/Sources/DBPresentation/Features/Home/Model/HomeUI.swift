//
//  HomeUI.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 13/12/26.
//

import SwiftUI
import DBDesignSystem

public struct HomeUI {
    public let header: DBHeaderModel
    
    public init() {
        self.header = .init(
            title: LocalizedStringKey("home.header.title"),
            subtitle: LocalizedStringKey("home.header.subtitle"),
            bundle: .module
        )
    }
}
