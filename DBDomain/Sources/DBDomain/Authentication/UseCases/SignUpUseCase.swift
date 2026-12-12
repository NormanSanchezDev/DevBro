public struct SignUpUseCase: Sendable {
    private let repository: any AuthenticationRepository

    public init(repository: any AuthenticationRepository) {
        self.repository = repository
    }

    public func execute(credentials: SignUpCredentials) async throws -> SignUpResult {
        try await repository.signUp(email: credentials.email, password: credentials.password)
    }
}
