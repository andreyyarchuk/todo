import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = ActivityViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: AppStyle.screenSpacing) {
                Text("todo")
                    .font(AppStyle.wordmarkFont)
                    .italic()
                    .tracking(-1.5)
                    .frame(maxWidth: .infinity)

                ActivityComposerView(
                    activityName: $viewModel.activityName,
                    isActivityActive: viewModel.activeActivity != nil,
                    onStart: viewModel.startActivity
                )

                ScrollView {
                    VStack(spacing: AppStyle.screenSpacing) {
                        if let activity = viewModel.activeActivity {
                            ActiveActivityCard(
                                activity: activity,
                                comment: $viewModel.activityComment,
                                onCancel: viewModel.cancelActivity,
                                onFinish: viewModel.finishActivity
                            )
                        }

                        ActivityHistoryView(records: viewModel.todayRecords)
                    }
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .padding(.horizontal, AppStyle.horizontalInset)
            .padding(.top, AppStyle.topInset)
        }
    }
}

#Preview {
    ContentView()
}
