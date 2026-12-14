import SwiftUI
import Testing
@testable import DBDesignSystem

@MainActor
@Test(arguments: [ColorScheme.light, .dark])
func tabBarBuildsWithTabsAndSections(colorScheme: ColorScheme) throws {
    let model = DBTabBarModel(
        tabs: [DBTab(id: "home", "Home", icon: "house")],
        sections: [DBSectionTab(id: "practice", "Practice", tabs: [DBTab(id: "quiz", "Quiz", icon: "brain", isProminent: true)])],
        bundle: .main
    )
    let bar = DBTabBar(model: model, selection: .constant("home")) { Text($0.id) }
        .environment(\.colorScheme, colorScheme)
        .frame(width: 390, height: 844)
    _ = try #require(ImageRenderer(content: bar).cgImage)
}

@Test func tabBarModelHasNoSectionsUnlessTheyAreGiven() {
    let model = DBTabBarModel(tabs: [DBTab(id: "home", "Home", icon: "house")], bundle: .main)
    #expect(model.sections.isEmpty)
    #expect(model.tabs.allSatisfy { !$0.isProminent })
    #expect(model.tabs.map(\.id) == ["home"])
}
