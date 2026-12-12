public struct ObserveAuthStateUseCase: Sendable {
    private let repository: any AuthenticationRepository

    public init(repository: any AuthenticationRepository) {
        self.repository = repository
    }

    public func execute() -> AsyncStream<AuthState> {
        repository.observeAuthState()
    }
}
