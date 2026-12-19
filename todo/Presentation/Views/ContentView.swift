import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = ActivityViewModel()
    @State private var recordToDelete: ActivityRecord?
    @State private var recordToEdit: ActivityRecord?

    var body: some View {
        NavigationStack {
            VStack(spacing: AppStyle.screenSpacing) {
                Text("todo")
                    .font(AppStyle.wordmarkFont)
                    .italic()
                    .tracking(-1.5)
                    .frame(maxWidth: .infinity)

                if viewModel.activeActivity == nil {
                    ActivityComposerView(
                        activityName: $viewModel.activityName,
                        isActivityActive: false,
                        onStart: viewModel.startActivity
                    )
                }

                ScrollViewReader { scrollProxy in
                    ScrollView {
                        VStack(spacing: AppStyle.screenSpacing) {
                            if let activity = viewModel.activeActivity {
                                ActiveActivityCard(
                                    activity: activity,
                                    comment: $viewModel.activityComment,
                                    onCancel: viewModel.cancelActivity,
                                    onFinish: viewModel.finishActivity
                                )
                                .id("active-activity-card")
                            }

                            ActivityHistoryView(
                                records: viewModel.todayRecords,
                                onDelete: { record in
                                    recordToDelete = record
                                },
                                onEdit: { record in
                                    recordToEdit = record
                                }
                            )
                        }
                    }
                    .scrollDismissesKeyboard(.interactively)
                    .onChange(of: viewModel.activeActivity != nil) { _, isActive in
                        guard isActive else { return }
                        withAnimation {
                            scrollProxy.scrollTo("active-activity-card", anchor: .top)
                        }
                    }
                }
            }
            .padding(.horizontal, AppStyle.horizontalInset)
            .padding(.top, AppStyle.topInset)
        }
        .sheet(item: $recordToEdit) { record in
            EditActivitySheet(record: record) { updatedRecord in
                viewModel.updateRecord(updatedRecord)
                recordToEdit = nil
            }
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
