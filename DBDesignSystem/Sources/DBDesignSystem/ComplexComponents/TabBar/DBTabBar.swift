//
//  DBTabBar.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 13/12/26.
//

import SwiftUI

/// The system tab bar, tinted with the theme's accent color.
///
/// The caller owns the selection and builds the screen of each tab. The system decides
/// the bar's material and the color of the unselected tabs.
///
/// ## Example
///
/// ```swift
/// struct Sections: View {
///     @State private var selection = "home"
///
///     var body: some View {
///         DBTabBar(
///             model: DBTabBarModel(
///                 tabs: [
///                     DBTab(id: "home", "tab_home", icon: "house"),
///                     DBTab(id: "profile", "tab_profile", icon: "person")
///                 ],
///                 bundle: .module
///             ),
///             selection: $selection
///         ) { tab in
///             Text(tab.id)
///         }
///     }
/// }
/// ```
public struct DBTabBar<Content: View>: View {
    @Environment(\.dbTheme) private var theme
    @Binding private var selection: String
    private let model: DBTabBarModel
    private let content: (DBTab) -> Content

    /// Creates a tab bar.
    ///
    /// - Parameters:
    ///   - model: The tabs and the bundle of their titles.
    ///   - selection: The ``DBTab/id`` of the visible tab.
    ///   - content: Builds the screen of a tab.
    public init(
        model: DBTabBarModel,
        selection: Binding<String>,
        @ViewBuilder content: @escaping (DBTab) -> Content
    ) {
        self.model = model
        self._selection = selection
        self.content = content
    }

    public var body: some View {
        TabView(selection: $selection) {
            ForEach(model.tabs) { tab in
                destination(for: tab)
            }
            ForEach(model.sections) { section in
                TabSection {
                    ForEach(section.sectionTabs) { tab in
                        destination(for: tab)
                    }
                } header: {
                    Text(section.sectionName, bundle: model.bundle)
                }
            }
        }
        .tabViewStyle(.sidebarAdaptable)
        .tint(theme.colors.accent)
    }

    private func destination(for tab: DBTab) -> some TabContent<String> {
        Tab(value: tab.id, role: tab.isProminent ? .prominent : nil) {
            content(tab)
        } label: {
            Label {
                Text(tab.title, bundle: model.bundle)
            } icon: {
                Image(systemName: tab.icon)
            }
        }
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    @Previewable @State var selection = "home"

    DBTabBar(
        model: .init(
            tabs: [
                .init(id: "home", "Home", icon: "house"),
                .init(id: "practice", "Practice", icon: "brain"),
                .init(id: "bro", "Bro", icon: "apple.intelligence", isProminent: true)
            ],
            bundle: .module
        ),
        selection: $selection
    ) { tab in
        Text(tab.title)
    }
}
#endif
