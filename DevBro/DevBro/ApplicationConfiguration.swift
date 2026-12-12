import DBData
import DBDomain
import Foundation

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
            
            guard let entry, !entry.isEmpty, !entry.hasPrefix("$(") else { return nil }
            return entry
        }

        guard let project = value("DEVBRO_SUPABASE_URL").flatMap(URL.init(string:)),
              project.scheme == "https", project.host != nil, project.user == nil, project.password == nil,
              let key = value("DEVBRO_SUPABASE_PUBLISHABLE_KEY"), key.hasPrefix("sb_publishable_"),
              let confirmation = value("DEVBRO_CONFIRMATION_URL").flatMap(URL.init(string:)),
              let oauth = value("DEVBRO_OAUTH_URL").flatMap(URL.init(string:)),
              Self.validCallback(confirmation), Self.validCallback(oauth), confirmation != oauth else { return nil }
        
        supabase = .init(
            projectURL: project,
            publishableKey: key,
            confirmationURL: confirmation,
            oauthURL: oauth
        )
        let configured = value("DEVBRO_AUTH_PROVIDERS")?.split(separator: ",") ?? []
        let enabled = Set(
            configured.compactMap {
                AuthProvider(rawValue: $0.trimmingCharacters(in: .whitespaces))
            }
        )
        providers = [.google, .linkedin, .apple].filter { enabled.contains($0) }
    }

    private static func validCallback(_ url: URL) -> Bool {
        url.scheme != nil && url.scheme != "http" && url.host != nil && !url.path.isEmpty &&
        url.user == nil && url.password == nil && url.query == nil && url.fragment == nil
    }
}
