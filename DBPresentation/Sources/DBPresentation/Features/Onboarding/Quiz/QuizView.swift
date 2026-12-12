import DBDesignSystem
import SwiftUI

public struct QuizView: View {
    @Environment(\.locale) private var locale
    @State var viewModel: QuizViewModel
    @State private var retry = 0
    
    public init(viewModel: QuizViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    public var body: some View {
        DBFlowPage(header: viewModel.header) {
            DBFlowFeedback(model: .init(message: viewModel.feedback, busy: viewModel.busy))
            if let question = viewModel.question {
                let index = viewModel.index
                ProgressView(value: Double(index + 1), total: Double(viewModel.total)) {
                    Text("quiz_progress \(index + 1) \(viewModel.total)", bundle: .module)
                }
                if let code = question.swiftCode, !code.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    CodeVisualizer(code: code).frame(minHeight: DBSize.size132)
                }
                ForEach(question.options.indices, id: \.self) { option in
                    DBButtonCard(model: .init(title: LocalizedStringKey(question.options[option]),
                                              checkState: viewModel.selection == option ? .checked : .unchecked)) {
                        viewModel.select(option)
                    }
                    .disabled(viewModel.busy)
                }
            }
        } actions: {
            if viewModel.question != nil {
                let index = viewModel.index
                DBButton(model: .init(title: "flow_continue", bundle: .module)) {
                    Task { await viewModel.advance(expectedIndex: index) }
                }
                .disabled(viewModel.selection == nil || viewModel.busy)
            } else if viewModel.feedback != nil {
                DBButton(model: .init(title: "flow_retry", bundle: .module)) { retry += 1 }
                    .disabled(viewModel.busy)
            }
        }
        .task(id: retry) {
            await viewModel.load(language: locale.language.languageCode?.identifier == "es" ? "Spanish" : "English")
        }
    }
}
