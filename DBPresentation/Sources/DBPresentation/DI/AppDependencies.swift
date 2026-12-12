import DBDomain
import SwiftUI

public struct AuthenticationUseCases: Sendable {
    let signIn: SignInWithEmailUseCase
    let signUp: SignUpUseCase
    let provider: SignInWithProviderUseCase
    let resend: ResendConfirmationUseCase
    let current: GetCurrentSessionUseCase
    let observe: ObserveAuthStateUseCase
    let signOut: SignOutUseCase

    public init(signIn: SignInWithEmailUseCase, signUp: SignUpUseCase, provider: SignInWithProviderUseCase,
                resend: ResendConfirmationUseCase, current: GetCurrentSessionUseCase,
                observe: ObserveAuthStateUseCase, signOut: SignOutUseCase) {
        self.signIn = signIn
        self.signUp = signUp
        self.provider = provider
        self.resend = resend
        self.current = current
        self.observe = observe
        self.signOut = signOut
    }
}

public struct OnboardingUseCases: Sendable {
    let load: GetOnboardingProgressUseCase
    let save: SaveOnboardingProgressUseCase
    let complete: CompleteOnboardingUseCase
    let quiz: GenerateOnboardingQuizUseCase

    public init(load: GetOnboardingProgressUseCase, save: SaveOnboardingProgressUseCase,
                complete: CompleteOnboardingUseCase, quiz: GenerateOnboardingQuizUseCase) {
        self.load = load
        self.save = save
        self.complete = complete
        self.quiz = quiz
    }
}

@MainActor
public struct AppDependencies {
    public let splashIcon: Image
    public let splashDuration: Duration
    let authentication: AuthenticationUseCases
    let onboarding: OnboardingUseCases
    let providers: [AuthProvider]
    let callbackURLs: [URL]

    public init(splashIcon: Image, splashDuration: Duration = .seconds(2),
                authentication: AuthenticationUseCases, onboarding: OnboardingUseCases,
                providers: [AuthProvider], confirmationURL: URL, oauthURL: URL) {
        self.splashIcon = splashIcon
        self.splashDuration = splashDuration
        self.authentication = authentication
        self.onboarding = onboarding
        self.providers = providers
        callbackURLs = [confirmationURL, oauthURL]
    }
}
