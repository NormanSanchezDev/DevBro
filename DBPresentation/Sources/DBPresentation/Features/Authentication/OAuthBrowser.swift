import AuthenticationServices
import Synchronization
import UIKit

@MainActor
public final class OAuthBrowser {
    private var active: ASWebAuthenticationSession?

    public func open(_ url: URL, returnURL: URL) async throws -> URL {
        guard active == nil, let scheme = returnURL.scheme,
              let window = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .first(where: { $0.activationState == .foregroundActive })?.keyWindow else {
            throw BrowserError.unavailable
        }
        let context = PresentationContext(window: window)
        defer { active = nil }

        let callback: ASWebAuthenticationSession.Callback
        if scheme == "https", let host = returnURL.host {
            callback = .https(host: host, path: returnURL.path)
        } else {
            callback = .customScheme(scheme)
        }

        defer { withExtendedLifetime(context) {} }
        return try await withTaskCancellationHandler {
            try Task.checkCancellation()
            return try await withCheckedThrowingContinuation { continuation in
                let pending = Mutex<CheckedContinuation<URL, any Error>?>(continuation)
                let finish: @Sendable (Result<URL, any Error>) -> Void = { result in
                    let previous = pending.withLock { current in
                        let previous = current
                        current = nil
                        return previous
                    }
                    previous?.resume(with: result)
                }
                let browser = ASWebAuthenticationSession(url: url, callback: callback) { url, error in
                    if (error as? ASWebAuthenticationSessionError)?.code == .canceledLogin {
                        finish(.failure(CancellationError()))
                    } else if let url {
                        finish(.success(url))
                    } else {
                        finish(.failure(error ?? BrowserError.unavailable))
                    }
                }
                browser.presentationContextProvider = context
                active = browser
                if !browser.start() { finish(.failure(BrowserError.unavailable)) }
            }
        } onCancel: {
            Task { @MainActor in self.active?.cancel() }
        }
    }

    private final class PresentationContext: NSObject, ASWebAuthenticationPresentationContextProviding {
        let window: UIWindow
        init(window: UIWindow) { self.window = window }

        func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor { window }
    }

    enum BrowserError: Error { case unavailable }
}
