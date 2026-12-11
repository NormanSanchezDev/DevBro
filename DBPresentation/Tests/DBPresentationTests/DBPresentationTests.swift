import SwiftUI
import Testing
import UIKit
@testable import DBPresentation

@MainActor
@Test func welcomeOpensExperienceAndBackReturnsToWelcome() {
    let router = AppRouter()
    let viewModel = WelcomeViewModel(router: router)

    #expect(viewModel.uiState.buttonModel.type == .primary)
    #expect(viewModel.uiState.disclaimerAI.title == "Powered by")
    #expect(viewModel.uiState.disclaimerAI.title2 == "Apple Intelligence")
    #expect(viewModel.uiState.disclaimerAI.imagePlacement == .bottom)
    #expect(viewModel.uiState.disclaimerAI.animatesSystemImage)

    viewModel.start()
    viewModel.start()
    #expect(router.path == [.programmingExperience])

    router.pop()
    #expect(router.path.isEmpty)
    #expect(router.root == .welcome)
}

@MainActor
@Test func clearingOrReplacingTheRootDismissesExperience() {
    let router = AppRouter()
    let welcome = WelcomeViewModel(router: router)

    welcome.start()
    router.popToRoot()
    #expect(router.root == .welcome)
    #expect(router.path.isEmpty)

    welcome.start()
    router.setRoot(.programmingExperience)
    #expect(router.root == .programmingExperience)
    #expect(router.path.isEmpty)
}

@MainActor
@Test func experienceSelectionCanChangeBetweenBothOptions() {
    let viewModel = ProgrammingExperienceViewModel()
    #expect(viewModel.uiState.options.map(\.experience) == [.experienced, .beginner])
    #expect(viewModel.uiState.options.map(\.card.checkState) == [.unchecked, .unchecked])

    viewModel.select(.experienced)
    #expect(viewModel.uiState.options.map(\.card.checkState) == [.checked, .unchecked])
    viewModel.select(.experienced)
    #expect(viewModel.uiState.selection == .experienced)
    viewModel.select(.beginner)
    #expect(viewModel.uiState.options.map(\.card.checkState) == [.unchecked, .checked])
}

@MainActor
@Test(arguments: [DynamicTypeSize.large, .accessibility5])
func programmingExperienceRendersOnCompactScreens(textSize: DynamicTypeSize) {
    let viewModel = ProgrammingExperienceViewModel()
    viewModel.select(.beginner)
    let screen = ProgrammingExperienceView(viewModel: viewModel)
        .environment(\.dynamicTypeSize, textSize)
        .environment(\.colorScheme, textSize.isAccessibilitySize ? .light : .dark)
        .frame(width: 320, height: 568)

    let renderer = ImageRenderer(content: screen)
    #expect(renderer.uiImage?.size == CGSize(width: 320, height: 568))
}

@MainActor
@Test func startupAndWelcomeRenderOnCompactScreens() {
    let size = CGSize(width: 320, height: 568)
    let welcome = WelcomeView(viewModel: .init(router: AppRouter()))
    let dependencies = AppDependencies(splashIcon: Image(systemName: "swift"))
    let welcomeImage = ImageRenderer(content: welcome.frame(width: size.width, height: size.height)).uiImage
    let startup = UIHostingController(rootView: RootView(dependencies: dependencies))

    #expect(welcomeImage?.size == size)
    #expect(startup.sizeThatFits(in: size) == size)
}
