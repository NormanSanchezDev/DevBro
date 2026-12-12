//
//  AppDependencies.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import DBDomain
import SwiftUI

@MainActor
public struct AppDependencies {
    public let splashIcon: Image
    public let splashDuration: Duration
    let authentication: AuthenticationUseCases
    let onboarding: OnboardingUseCases
    let assessment: AssessmentUseCases
    let providers: [AuthProvider]
    let callbackURLs: [URL]

    public init(
        splashIcon: Image,
        splashDuration: Duration = .seconds(2),
        authentication: AuthenticationUseCases,
        onboarding: OnboardingUseCases,
        assessment: AssessmentUseCases,
        providers: [AuthProvider],
        confirmationURL: URL,
        oauthURL: URL
    ) {
        self.splashIcon = splashIcon
        self.splashDuration = splashDuration
        self.authentication = authentication
        self.onboarding = onboarding
        self.assessment = assessment
        self.providers = providers
        callbackURLs = [confirmationURL, oauthURL]
    }
}
