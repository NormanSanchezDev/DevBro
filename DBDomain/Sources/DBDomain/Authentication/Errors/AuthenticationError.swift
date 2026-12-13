//
//  AuthenticationError.swift
//  DBShared
//
//  Created by Norman Sánchez on 11/12/26.
//

import Foundation

public enum AuthenticationError: Error, Equatable, Sendable {
    case invalidInput
    case invalidCredentials
    case confirmationRequired
    case invalidCallback
    case emailTaken
    case unavailable
}
