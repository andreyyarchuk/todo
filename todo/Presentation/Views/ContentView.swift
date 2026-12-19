import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = ActivityViewModel()
    @State private var recordToDelete: ActivityRecord?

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

                        ActivityHistoryView(records: viewModel.todayRecords) { record in
                            recordToDelete = record
                        }
                    }
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .padding(.horizontal, AppStyle.horizontalInset)
            .padding(.top, AppStyle.topInset)
        }
        .overlay {
            if let record = recordToDelete {
                DeleteConfirmationDialog(
                    recordTitle: record.title,
                    onConfirm: {
                        viewModel.deleteRecord(id: record.id)
                        recordToDelete = nil
                    },
                    onCancel: {
                        recordToDelete = nil
                    }
                )
                .transition(.opacity.combined(with: .scale(scale: 0.96)))
                .zIndex(1)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: recordToDelete != nil)
    }
}

#Preview {
    ContentView()
}
