public struct SignUpUseCase: Sendable {
    private let repository: any AuthenticationRepository

    public init(repository: any AuthenticationRepository) {
        self.repository = repository
    }

    public func execute(credentials: SignUpCredentials) async throws -> SignUpResult {
        guard EmailAddressRule.issue(in: credentials.email) == nil,
              PasswordRequirement.allSatisfied(by: credentials.password) else {
            throw AuthenticationError.invalidInput
        }
        return try await repository.signUp(email: credentials.email, password: credentials.password)
    }
}
