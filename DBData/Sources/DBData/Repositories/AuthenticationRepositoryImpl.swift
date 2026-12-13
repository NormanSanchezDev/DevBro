//
//  AuthenticationRepositoryImpl.swift
//  DBData
//
//  Created by Norman Sánchez on 11/12/26.
//

import Foundation
import OSLog
import DBDomain
import Supabase

public struct AuthenticationRepositoryImpl: AuthenticationRepository {
    private let source: any AuthenticationRemoteDataSource

    public init(source: SupabaseAuthenticationDataSource) {
        self.source = source
    }

    init(remoteSource: any AuthenticationRemoteDataSource) {
        source = remoteSource
    }

    public func signIn(email: String, password: String) async throws -> AuthSession {
        try await perform { Self.map(try await source.signIn(email: email, password: password)) }
    }

    public func signUp(email: String, password: String) async throws -> SignUpResult {
        try await perform {
            let result = try await source.signUp(email: email, password: password)
            if let session = result.session { return .authenticated(Self.map(session)) }
            if result.user.identities?.isEmpty == true { throw AuthenticationError.emailTaken }
            return .confirmationRequired(userID: result.user.id)
        }
    }

    public func beginOAuth(_ provider: AuthProvider) async throws -> URL {
        try await perform {
            switch provider {
            case .google: try source.beginOAuth(.google)
            case .linkedin: try source.beginOAuth(.linkedinOIDC)
            case .apple: throw AuthenticationError.invalidInput
            }
        }
    }

    public func completeCallback(_ url: URL) async throws -> AuthSession {
        do {
            return Self.map(try await source.complete(url))
        } catch is CancellationError {
            throw CancellationError()
        } catch is URLError {
            throw AuthenticationError.unavailable
        } catch SupabaseAuthenticationDataSource.CallbackError.expired {
            throw AuthenticationError.linkExpired
        } catch {
            Self.logger.error("Callback rejected: \(Self.reason(error), privacy: .public)")
            throw AuthenticationError.invalidCallback
        }
    }

    public func signInWithApple(idToken: String, nonce: String) async throws -> AuthSession {
        try await perform { Self.map(try await source.signInWithApple(idToken: idToken, nonce: nonce)) }
    }

    public func signOut() async throws {
        try await perform { try await source.signOut() }
    }

    public func getCurrentSession() async throws -> AuthSession? {
        do {
            return Self.map(try await source.currentSession())
        } catch AuthError.sessionMissing {
            return nil
        } catch let error as AuthError where [.refreshTokenNotFound, .refreshTokenAlreadyUsed, .userBanned, .sessionNotFound, .sessionExpired].contains(error.errorCode) {
            return nil
        } catch {
            throw Self.map(error)
        }
    }

    public func observeAuthState() -> AsyncStream<AuthState> {
        AsyncStream { continuation in
            let task = Task {
                for await (event, session) in source.states() {
                    switch event {
                    case .signedOut:
                        continuation.yield(.signedOut)
                    case .signedIn, .tokenRefreshed, .userUpdated:
                        if let session, !session.isExpired {
                            continuation.yield(.authenticated(Self.map(session)))
                        }
                    default:
                        break
                    }
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }

    public func resendConfirmation(email: String) async throws {
        try await perform { try await source.resend(email: email) }
    }

    private func perform<Value>(_ operation: () async throws -> Value) async throws -> Value {
        do { return try await operation() }
        catch { throw Self.map(error) }
    }

    private static let logger = Logger(subsystem: "dev.normansanchez.DevBro", category: "auth")

    /// Only the server code or the error type: descriptions can carry the callback URL.
    private static func reason(_ error: any Error) -> String {
        (error as? AuthError)?.errorCode.rawValue ?? String(describing: type(of: error))
    }

    static func map(_ session: Session) -> AuthSession {
        let user = session.user
        return AuthSession(
            user: .init(
                id: user.id, email: user.email,
                displayName: user.userMetadata["full_name"]?.stringValue ?? user.userMetadata["name"]?.stringValue,
                avatarURL: user.userMetadata["avatar_url"]?.stringValue.flatMap(URL.init(string:)),
                isEmailVerified: user.emailConfirmedAt != nil
            ),
            expiresAt: Date(timeIntervalSince1970: session.expiresAt)
        )
    }

    static func map(_ error: any Error) -> any Error {
        if error is CancellationError || error is AuthenticationError { return error }
        guard let error = error as? AuthError else { return AuthenticationError.unavailable }
        switch error.errorCode {
        case .invalidCredentials: return AuthenticationError.invalidCredentials
        case .emailNotConfirmed: return AuthenticationError.confirmationRequired
        case .emailExists, .userAlreadyExists: return AuthenticationError.emailTaken
        case .validationFailed, .weakPassword: return AuthenticationError.invalidInput
        case .overEmailSendRateLimit, .overRequestRateLimit: return AuthenticationError.rateLimited
        default: return AuthenticationError.unavailable
        }
    }
}
