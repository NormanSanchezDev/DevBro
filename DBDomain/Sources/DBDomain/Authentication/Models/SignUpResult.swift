//
//  SignUpResult.swift
//  DBDomain
//
//  Created by Norman Sánchez on 11/12/26.
//

import Foundation

public enum SignUpResult: Sendable {
    case confirmationRequired
    case authenticated(AuthSession)
}
