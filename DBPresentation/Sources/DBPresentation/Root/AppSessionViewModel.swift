//
//  AppSessionViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import DBDomain
import Foundation
import Observation

@MainActor
@Observable
public final class AppSessionViewModel {
    enum Startup: Equatable { case loading, ready, failed }

    let router: AppRouter
    let authentication: AuthenticationUseCases
    let onboarding: OnboardingUseCases
    private let assessments: AssessmentUseCases
    private(set) var synchronization: Task<Void, Never>?
    private let callbackURLs: [URL]
    private(set) var startup = Startup.loading
    private(set) var session: AuthSession?
    private(set) var progress = OnboardingProgress()
    private(set) var saving = false
    private(set) var authenticating = false
    private(set) var error: FlowMessage?
    private(set) var signInError = FlowMessage.unavailable
    private var initialized = false
    private var restoring = false
    private var generation = 0
    private var pendingCallback: URL?
    private var callbackInFlight: URL?
    private var lastCompletedCallback: URL?
    private var deferredState: AuthState?

    public init(router: AppRouter, dependencies: AppDependencies) {
        self.router = router
        authentication = dependencies.authentication
        onboarding = dependencies.onboarding
        assessments = dependencies.assessment
        callbackURLs = dependencies.callbackURLs
    }

    public func run() async {
        async let observation: Void = observe()
        await restore()
        await observation
    }

    public func restore() async {
        guard !restoring else { return }
        restoring = true
        defer { restoring = false }
        startup = .loading
        do {
            progress = try await onboarding.load.execute()
            try Task.checkCancellation()
            initialized = true
            let revision = generation
            let restored = try await authentication.current.execute()
            try Task.checkCancellation()
            if let deferredState {
                self.deferredState = nil
                await apply(deferredState)
            } else if revision == generation, let restored, restored.isValid {
                await apply(.authenticated(restored))
            }
            if session == nil { routeUnauthenticated() }
            startup = .ready
            if let url = pendingCallback {
                pendingCallback = nil
                await receive(url)
            }
        } catch is CancellationError {
            return
        } catch {
            if let deferredState {
                self.deferredState = nil
                await apply(deferredState)
                if session == nil { routeUnauthenticated() }
                startup = .ready
            } else {
                startup = .failed
            }
        }
    }

    private func observe() async {
        for await state in authentication.observe.execute() {
            guard !Task.isCancelled else { return }
            if restoring || !initialized || authenticating || saving {
                deferredState = state
            } else {
                await apply(state)
                if startup == .failed, session != nil { startup = .ready }
            }
        }
    }

    public func revalidate(_ expiry: Date) async {
        guard session?.expiresAt == expiry else { return }
        do {
            try await Task.sleep(for: .seconds(max(0, expiry.timeIntervalSinceNow)))
            let updated = try await authentication.current.execute()
            guard session?.expiresAt == expiry, !Task.isCancelled else { return }
            await apply(updated.flatMap { $0.isValid ? .authenticated($0) : nil } ?? .signedOut)
        } catch is CancellationError {
            return
        } catch {
            if session?.expiresAt == expiry { await apply(.signedOut) }
        }
    }

    private func apply(_ state: AuthState) async {
        generation += 1
        switch state {
        case .authenticated(let authenticated):
            guard authenticated.isValid else { return }
            let revision = generation
            session = authenticated
            let matchesDraft = progress.pendingUserID == authenticated.user.id
            if !progress.hasAuthenticated || matchesDraft {
                saving = true
                defer { saving = false }
                do {
                    let saved = try await onboarding.complete.execute(progress, for: authenticated.user.id)
                    guard generation == revision else { return }
                    progress = saved
                } catch {
                    self.error = .saveFailed
                }
            }
            guard generation == revision else { return }
            if let deferredState {
                self.deferredState = nil
                if deferredState != state {
                    await apply(deferredState)
                    return
                }
            }
            if router.root != .main { router.setRoot(.main) }
            synchronize()
        case .signedOut:
            let wasAuthenticated = session != nil || router.root == .main
            session = nil
            if wasAuthenticated { router.setRoot(.signIn) }
        }
    }

    private func routeUnauthenticated() {
        if progress.pendingEmail != nil && progress.step == .confirmation {
            router.setRoot(progress.pendingEmailConfirmed == true ? .signIn : .confirmation)
        } else if progress.step != .welcome {
            let steps: [AppRoute]
            if progress.experience == .experienced {
                steps = [.programmingExperience, .tutorial, .quiz, .seniorityAssigned, .howItWorks, .registration, .signUp]
            } else {
                steps = [.programmingExperience, .howItWorks, .registration, .signUp]
            }
            router.setRoot(.welcome)
            if let destination = steps.firstIndex(of: progress.step.route) {
                router.path = Array(steps.prefix(through: destination))
            }
        } else {
            router.setRoot(progress.hasAuthenticated ? .signIn : .welcome)
        }
    }

    @discardableResult
    public func save(_ updated: OnboardingProgress) async -> Bool {
        guard !saving else { return false }
        saving = true
        defer { saving = false }
        do {
            try await onboarding.save.execute(updated)
            progress = updated
            error = nil
            return true
        } catch {
            self.error = .saveFailed
            return false
        }
    }

    public func advance(from source: AppRoute, to step: OnboardingStep,
                 update: (inout OnboardingProgress) -> Void = { _ in }) async {
        guard router.current == source, !saving, session == nil else { return }
        var updated = progress
        updated.step = step
        update(&updated)
        if await save(updated), router.current == source, session == nil {
            router.push(step.route)
        }
        await drainAuthState()
    }

    public func changeExperience(_ experience: ProgrammingExperience) async {
        await advance(from: .programmingExperience, to: experience == .experienced ? .quizTutorial : .introduction) {
            if $0.experience != experience { $0.assessment = nil }
            $0.experience = experience
        }
    }

    public func restartOnboarding() async {
        guard !authenticating else { return }
        var updated = progress
        updated.resetDraft()
        if await save(updated) {
            router.setRoot(.welcome)
        }
        await drainAuthState()
    }

    public func beginAuthentication() -> Bool {
        guard !authenticating, !saving else { return false }
        authenticating = true
        error = nil
        return true
    }

    public func finishAuthentication(_ result: AuthSession? = nil) async {
        authenticating = false
        let state = deferredState ?? result.map(AuthState.authenticated)
        deferredState = nil
        if let state { await apply(state) }
    }

    public func finishSignOut() async {
        authenticating = false
        deferredState = nil
        await apply(.signedOut)
    }

    public func showSignInError(_ message: FlowMessage) {
        guard router.current == .signIn else { return }
        signInError = message
        router.push(.authenticationError)
    }

    /// Uploads the pending assessments of the signed in account without blocking the flow.
    /// Failures stay pending and are retried on the next call.
    public func synchronize() {
        guard let userID = session?.user.id else { return }
        synchronization = Task { [useCase = assessments.synchronize] in
            _ = try? await useCase.execute(for: userID)
        }
    }

    func finishSynchronization() async {
        if let synchronization { await synchronization.value }
    }

    private func reserveAssessment(for userID: UUID) async {
        guard let assessmentID = progress.assessment?.id else { return }
        try? await assessments.synchronize.reserve(assessmentID, for: userID)
    }

    public func drainAuthState() async {
        guard !authenticating, !saving, let state = deferredState else { return }
        deferredState = nil
        await apply(state)
    }

    public func registerPending(email: String, userID: UUID, confirmation: Bool) async -> Bool {
        var updated = progress
        updated.pendingEmail = email
        updated.pendingUserID = userID
        updated.pendingEmailConfirmed = nil
        if confirmation { updated.step = .confirmation }
        guard await save(updated) else { return false }
        await reserveAssessment(for: userID)
        if confirmation { router.setRoot(.confirmation) }
        return true
    }

    public func prepareOAuth(_ registering: Bool) async -> Bool {
        let pending = registering ? true : nil
        guard progress.pendingOAuthRegistration != pending else { return true }
        var updated = progress
        updated.pendingOAuthRegistration = pending
        return await save(updated)
    }

    public func associateOAuthRegistration(_ authenticated: AuthSession, registering: Bool) async {
        guard registering else { return }
        var updated = progress
        updated.pendingUserID = authenticated.user.id
        updated.pendingOAuthRegistration = nil
        if await save(updated) { await reserveAssessment(for: authenticated.user.id) }
    }

    public func receive(_ url: URL, fromBrowser: Bool = false) async {
        guard let index = callbackURLs.firstIndex(where: {
            $0.scheme == url.scheme && $0.host == url.host && $0.port == url.port && $0.path == url.path
        }) else { return }
        guard startup == .ready else {
            pendingCallback = url
            return
        }
        guard lastCompletedCallback != url, callbackInFlight == nil,
              fromBrowser ? authenticating : (session == nil && beginAuthentication()) else { return }
        callbackInFlight = url
        defer { callbackInFlight = nil }
        do {
            let authenticated = try await authentication.provider.complete(url)
            if index == 0 {
                guard authenticated.user.isEmailVerified else { throw AuthenticationError.invalidCallback }
                guard let current = try await authentication.current.execute(),
                      current.user.id == authenticated.user.id, current.isValid else {
                    if progress.pendingUserID == authenticated.user.id {
                        var updated = progress
                        updated.pendingEmailConfirmed = true
                        _ = await save(updated)
                    }
                    lastCompletedCallback = url
                    deferredState = nil
                    await finishAuthentication()
                    router.setRoot(.signIn)
                    return
                }
                lastCompletedCallback = url
                await finishAuthentication(current)
            } else {
                guard authenticated.isValid else { throw AuthenticationError.invalidCallback }
                lastCompletedCallback = url
                await associateOAuthRegistration(authenticated, registering: progress.pendingOAuthRegistration == true)
                await finishAuthentication(authenticated)
            }
        } catch {
            if index == 1 { _ = await prepareOAuth(false) }
            self.error = .linkFailed
            deferredState = nil
            await finishAuthentication()
        }
    }
}
