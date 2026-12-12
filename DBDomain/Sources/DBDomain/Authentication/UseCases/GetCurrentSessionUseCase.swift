public struct GetCurrentSessionUseCase: Sendable {
    private let repository: any AuthenticationRepository

    public init(repository: any AuthenticationRepository) {
        self.repository = repository
    }

    public func execute() async throws -> AuthSession? {
        try await repository.getCurrentSession()
    }
}
