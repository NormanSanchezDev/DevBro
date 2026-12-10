//
//  ImageAnalyzerError.swift
//  DBCore
//
//  Created by Norman Sánchez on 10/12/26.
//

import Foundation

public enum ImageAnalyzerError: LocalizedError {

    case invalidImage
    case emptyContent

    public var errorDescription: String? {
        switch self {
        case .invalidImage:
            return "The selected image could not be processed."

        case .emptyContent:
            return "No recognizable content was found."
        }
    }
}
