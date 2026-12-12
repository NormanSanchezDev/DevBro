import SwiftUI
import Testing
@testable import DBDesignSystem

@MainActor
@Test(arguments: [ColorScheme.light, ColorScheme.dark])
func onboardingFieldsAndActionsFitCompactWidth(scheme: ColorScheme) throws {
    let view = VStack(spacing: DBSpacing.small) {
        DBHeaderView(model: .init(title: "Start learning", subtitle: "Keep your progress.", bundle: .main))
        DBInput(model: .init(title: "Email", kind: .email), value: .constant("learner@example.com"))
        DBInput(model: .init(title: "Password", kind: .password), value: .constant("existing password"))
        DBInput(model: .init(title: "New password", kind: .newPassword), value: .constant(""))
        DBButton(model: .init(title: "Continue")) {}
        DBButton(model: .init(title: "I already have an account", type: .tertiary)) {}
        DBButtonCard(model: .init(title: "Answer", checkState: .checked)) {}
    }
    let image = try #require(ImageRenderer(content: view
        .environment(\.colorScheme, scheme)
        .environment(\.dynamicTypeSize, .accessibility3)
        .frame(width: 320)).cgImage)
    #expect(image.size.width == 320)
    #expect(image.size.height >= 44 * 6)
}

@MainActor
@Test(arguments: [ColorScheme.light, ColorScheme.dark])
func lessonExampleRendersSyntaxAndFallbackImages(scheme: ColorScheme) throws {
    let code = """
    ```swift
    import SwiftUI
    /// An example
    struct Lesson: View {
        let name = "DevBro"
        @State var index = 0
        var body: some View {
            Text(name + "\\(index)") // Show current progress
        }
    }
    ```
    """
    let view = DBBackground(isAnimated: false) {
        VStack {
            DBImage(model: .init(systemImage: "swift", accessibilityLabel: "Swift"))
            DBImage(model: .init(placeholder: Image(systemName: "questionmark.circle"),
                                 action: {}, accessibilityActionLabel: "Show example"), contentMode: .fill)
            DBCodeVisualizer(code: code).frame(height: 210)
        }
        .padding()
    }
    let image = try #require(ImageRenderer(content: view
        .environment(\.colorScheme, scheme)
        .frame(width: 320, height: 400)).cgImage)
    #expect(image.size == CGSize(width: 320, height: 400))
    #expect(DBCodeVisualizer.stripCodeFences(from: code).contains("struct Lesson: View"))
}

@MainActor
@Test func contentCardsRenderWithLongLocalizedContent() throws {
    for type in DBCardType.allCases {
        let view = DBCardView {
            DBCard(model: .init(title: .init("Práctica aplicada"),
                                subtitle: .init("Ejemplo de programación"),
                                description: .init("Consulta este ejemplo cuando quieras retomar tu progreso."),
                                imageBackground: Image(systemName: "swift"),
                                backgroundGradient: Gradient(colors: [.purple, .black])), type: type)
        }
        let image = try #require(ImageRenderer(content: view
            .environment(\.dynamicTypeSize, .accessibility3)
            .frame(width: 320)).cgImage)
        #expect(image.size.width == 320)
        #expect(image.size.height >= 44)
    }
}

@MainActor
@Test(arguments: [ColorScheme.light, ColorScheme.dark])
func lessonFeedbackAndAnimatedBackgroundRenderInBothThemes(scheme: ColorScheme) throws {
    let action = DBChatBubbleAction(id: "copy", title: "Copy", systemImage: "doc.on.doc") {}
    let missingFile = URL(fileURLWithPath: "/nonexistent/example.png")
    let view = DBBackground {
        VStack {
            DBChatBubble(text: "What does **state** mean?", role: .user)
            DBChatBubble(text: "State is information your app can change.", role: .assistant, actions: [action])
            DBChatTypingIndicator()
            DBImageLoader().frame(height: 48)
            DBImage(model: .init(url: missingFile, accessibilityLabel: "Example image"))
                .frame(width: 80, height: 48)
        }
        .padding(DBSpacing.small)
    }
    let renderer = ImageRenderer(content: view
        .environment(\.colorScheme, scheme)
        .frame(width: 320, height: 430))
    let image = try #require(renderer.cgImage)
    #expect(image.size == CGSize(width: 320, height: 430))
}
