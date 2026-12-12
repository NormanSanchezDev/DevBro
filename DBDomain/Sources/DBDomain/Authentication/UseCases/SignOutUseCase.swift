public struct SignOutUseCase: Sendable {
    private let repository: any AuthenticationRepository

    public init(repository: any AuthenticationRepository) {
        self.repository = repository
    }

    public func execute() async throws {
        try await repository.signOut()
    }
}
