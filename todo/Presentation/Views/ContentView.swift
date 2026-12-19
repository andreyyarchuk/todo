import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = ActivityViewModel()
    @State private var recordToDelete: ActivityRecord?
    @State private var recordToEdit: ActivityRecord?
    @State private var isCalendarPresented = false

    var body: some View {
        NavigationStack {
            VStack(spacing: AppStyle.screenSpacing) {
                ZStack {
                    Text("todo")
                        .font(AppStyle.wordmarkFont)
                        .italic()
                        .tracking(-1.5)
                    HStack {
                        Spacer()
                        Button {
                            viewModel.refreshCalendarDays(for: viewModel.selectedDate)
                            isCalendarPresented = true
                        } label: {
                            Image(systemName: "calendar")
                                .font(.title3)
                                .foregroundStyle(.secondary)
                                .frame(width: 44, height: 44)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Open calendar")
                    }
                }

                if viewModel.isShowingToday && viewModel.activeActivity == nil {
                    ActivityComposerView(
                        activityName: $viewModel.activityName,
                        isActivityActive: false,
                        onStart: viewModel.startActivity
                    )
                }

                ScrollViewReader { scrollProxy in
                    ScrollView {
                        VStack(spacing: AppStyle.screenSpacing) {
                            if viewModel.isShowingToday, let activity = viewModel.activeActivity {
                                ActiveActivityCard(
                                    activity: activity,
                                    comment: $viewModel.activityComment,
                                    onCancel: viewModel.cancelActivity,
                                    onFinish: viewModel.finishActivity
                                )
                                .id("active-activity-card")
                            }

                            ActivityHistoryView(
                                records: viewModel.records,
                                title: viewModel.selectedDayTitle,
                                subtitle: viewModel.selectedDayAge,
                                emptyMessage: viewModel.isShowingToday
                                    ? "No entries yet. Start your first activity!"
                                    : "No activities recorded on this day.",
                                onDelete: { record in
                                    recordToDelete = record
                                },
                                onEdit: { record in
                                    recordToEdit = record
                                },
                                onToday: viewModel.showToday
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
        .sheet(isPresented: $isCalendarPresented) {
            ActivityCalendarSheet(
                selectedDate: viewModel.selectedDate,
                markedDays: viewModel.calendarActivityDays,
                onSelectDate: viewModel.selectDate,
                onMonthChange: viewModel.refreshCalendarDays
            )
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
        .alert("Database error", isPresented: Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }
}

#Preview {
    ContentView()
}
