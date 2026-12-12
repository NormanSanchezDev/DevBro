public struct ResendConfirmationUseCase: Sendable {
    private let repository: any AuthenticationRepository

    public init(repository: any AuthenticationRepository) {
        self.repository = repository
    }

    public func execute(email: String) async throws {
        try await repository.resendConfirmation(email: email)
    }
}
