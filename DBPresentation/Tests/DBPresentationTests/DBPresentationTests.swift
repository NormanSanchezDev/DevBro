import Testing
@testable import DBPresentation

@Test func welcomeActionIsDisabledUntilADestinationExists() {
    #expect(WelcomeUI().buttonModel.type == .disabled)
}
