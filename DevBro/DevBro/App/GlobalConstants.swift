//
//  GlobalConstants.swift
//  DevBro
//
//  Created by Norman Sánchez on 11/12/26.
//

import Foundation

public enum GlobalConstants {
    static let environmentVariableUITestRun: String = "DEVBRO_UI_TEST_RUN"
    static let progressFilePath: String = "DevBro/onboarding.json"
    
    static func getTemporaryPath(_ id: UUID) -> String {
        "DevBro/UI-tests/\(id).json"
    }
}
