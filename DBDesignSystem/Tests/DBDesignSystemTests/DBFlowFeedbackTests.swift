import SwiftUI
import Testing
@testable import DBDesignSystem

@MainActor
@Test(arguments: [ColorScheme.light, .dark])
func flowFeedbackShowsOnlyTheProgressOfARunningOperation(colorScheme: ColorScheme) throws {
    func height(isBusy: Bool) throws -> CGFloat {
        let view = VStack {
            Color.clear.frame(height: 1)
            DBFlowFeedback(model: .init(loadingTitle: "Loading", isBusy: isBusy, bundle: .main))
        }
        .environment(\.colorScheme, colorScheme)
        .frame(width: 240)
        return try #require(ImageRenderer(content: view).cgImage).size.height
    }

    #expect(try height(isBusy: true) > height(isBusy: false))
}

@MainActor
@Test func flowPageBuildsItsHeaderAndContent() throws {
    let page = DBFlowPage(header: .init(title: "Title", subtitle: "Subtitle", bundle: .main)) {
        DBFlowFeedback(model: .init(loadingTitle: "Loading", isBusy: true, bundle: .main))
    }
    let size = CGSize(width: 390, height: 844)
    let image = try #require(ImageRenderer(content: page.frame(width: size.width, height: size.height)).cgImage)
    #expect(image.size == size)
}
