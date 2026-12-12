import DBData
import DBDomain
import Foundation
import Testing
@testable import DevBro

struct DevBroTests {
    private let environment = [
        "DEVBRO_SUPABASE_URL": "https://fixture.example",
        "DEVBRO_SUPABASE_PUBLISHABLE_KEY": "sb_publishable_fixture",
        "DEVBRO_CONFIRMATION_URL": "devbro://auth/confirm",
        "DEVBRO_OAUTH_URL": "devbro://auth/oauth",
        "DEVBRO_AUTH_PROVIDERS": "linkedin, google, unknown, apple, google"
    ]

    @MainActor
    @Test func validSettingsComposeTheApplication() throws {
        let configuration = try #require(ApplicationConfiguration(environment: environment))
        #expect(configuration.supabase.projectURL.host == "fixture.example")
        #expect(configuration.providers.map(\.rawValue) == ["google", "linkedin", "apple"])
        #expect(DevBroApp.assemble(configuration: configuration) != nil)
    }

    @MainActor
    @Test(arguments: [
        ("DEVBRO_SUPABASE_URL", "http://fixture.example"),
        ("DEVBRO_SUPABASE_URL", "https://name:password@fixture.example"),
        ("DEVBRO_SUPABASE_PUBLISHABLE_KEY", "sb_secret_fixture"),
        ("DEVBRO_CONFIRMATION_URL", "http://example.com/confirm"),
        ("DEVBRO_OAUTH_URL", "devbro://auth/confirm"),
        ("DEVBRO_OAUTH_URL", "devbro://auth/oauth?code=prefilled"),
        ("DEVBRO_OAUTH_URL", "$(UNEXPANDED)")
    ])
    func rejectsInvalidSettings(key: String, value: String) {
        var invalid = environment
        invalid[key] = value
        #expect(ApplicationConfiguration(environment: invalid) == nil)
        #expect(DevBroApp.assemble(configuration: nil) == nil)
    }
}
