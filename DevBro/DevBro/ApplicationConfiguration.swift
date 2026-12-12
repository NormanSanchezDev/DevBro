import DBData
import DBDomain
import Foundation
import TipKit

struct ApplicationConfiguration {
    let supabase: SupabaseConfiguration
    let providers: [AuthProvider]

    init?(
        bundle: Bundle = .main,
        environment: [String: String] = ProcessInfo.processInfo.environment
    ) {
        func value(_ key: String) -> String? {
            let entry = (environment[key] ?? bundle.object(forInfoDictionaryKey: key) as? String)?
                .trimmingCharacters(in: .whitespacesAndNewlines)
            
            guard let entry,
                    !entry.isEmpty,
                    !entry.hasPrefix(GlobalConstants.bundlePrefix) else { return nil }
            return entry
        }

        guard let project = value(GlobalConstants.supabaseURLKey).flatMap(URL.init(string:)),
              project.scheme == GlobalConstants.secureHttpProtocol, project.host != nil, project.user == nil, project.password == nil,
              let key = value(GlobalConstants.supabasePublishableKey), key.hasPrefix(GlobalConstants.publishablePrefixKey),
              let confirmation = value(GlobalConstants.supabaseProjectURLKey).flatMap(URL.init(string:)),
              let oauth = value(GlobalConstants.supabaseOAuthURLKey).flatMap(URL.init(string:)),
              Self.validCallback(confirmation), Self.validCallback(oauth), confirmation != oauth else { return nil }
        
        supabase = .init(
            projectURL: project,
            publishableKey: key,
            confirmationURL: confirmation,
            oauthURL: oauth
        )
        let configured = value(GlobalConstants.devProviders)?.split(separator: GlobalConstants.separator) ?? []
        let enabled = Set(
            configured.compactMap {
                AuthProvider(rawValue: $0.trimmingCharacters(in: .whitespaces))
            }
        )
        providers = [.google, .linkedin, .apple].filter { enabled.contains($0) }
        try? Tips.configure()
    }

    private static func validCallback(_ url: URL) -> Bool {
        url.scheme != nil && url.scheme != GlobalConstants.httpProtocol && url.host != nil && !url.path.isEmpty &&
        url.user == nil && url.password == nil && url.query == nil && url.fragment == nil
    }
}
