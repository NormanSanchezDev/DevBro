//
//  WebAuthenticationSession+OAuth.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import AuthenticationServices
import DBDomain
import SwiftUI

extension WebAuthenticationSession {
    /// Opens a provider's authorization page and returns the callback URL.
    ///
    /// A `https` return URL with a host is matched as a universal link and any other
    /// scheme as a custom scheme. Closing the browser throws `CancellationError`.
    func authorize(_ url: URL, returnURL: URL) async throws -> URL {
        guard let scheme = returnURL.scheme else { throw AuthenticationError.unavailable }
        let callback: ASWebAuthenticationSession.Callback
        if scheme == "https", let host = returnURL.host {
            callback = .https(host: host, path: returnURL.path)
        } else {
            callback = .customScheme(scheme)
        }
        do {
            return try await authenticate(using: url, callback: callback, additionalHeaderFields: [:])
        } catch let error as ASWebAuthenticationSessionError where error.code == .canceledLogin {
            throw CancellationError()
        }
    }
}
