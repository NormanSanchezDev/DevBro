//
//  WelcomeViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import Foundation
import Observation

@Observable
public final class WelcomeViewModel {
    public private(set) var uiState: WelcomeUI = .init()
    
    public init() {
        
    }
}
