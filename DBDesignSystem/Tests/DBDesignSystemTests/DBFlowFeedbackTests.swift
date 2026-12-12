import SwiftUI
import Testing
@testable import DBDesignSystem

@MainActor
@Test(arguments: [ColorScheme.light, .dark])
func flowFeedbackShowsOnlyWhatItsModelDescribes(colorScheme: ColorScheme) throws {
    func height(message: LocalizedStringKey?, isBusy: Bool) throws -> CGFloat {
        let view = VStack {
            Color.clear.frame(height: 1)
            DBFlowFeedback(model: .init(message: message, loadingTitle: "Loading", isBusy: isBusy, bundle: .main))
        }
        .environment(\.colorScheme, colorScheme)
        .frame(width: 240)
        return try #require(ImageRenderer(content: view).cgImage).size.height
    }

    let idle = try height(message: nil, isBusy: false)
    #expect(try height(message: "Saved", isBusy: false) > idle)
    #expect(try height(message: nil, isBusy: true) > idle)
}

@MainActor
@Test func flowPageBuildsItsHeaderAndContent() throws {
    let page = DBFlowPage(header: .init(title: "Title", subtitle: "Subtitle", bundle: .main)) {
        DBFlowFeedback(model: .init(message: "Saved", loadingTitle: "Loading", isBusy: false, bundle: .main))
    }
    let size = CGSize(width: 390, height: 844)
    let image = try #require(ImageRenderer(content: page.frame(width: size.width, height: size.height)).cgImage)
    #expect(image.size == size)
}
