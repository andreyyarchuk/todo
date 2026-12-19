import SwiftUI

struct EditActivitySheet: View {
    let record: ActivityRecord
    let onSave: (ActivityRecord) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var title: String
    @State private var startTime: Date
    @State private var endTime: Date
    @State private var comment: String

    init(record: ActivityRecord, onSave: @escaping (ActivityRecord) -> Void) {
        self.record = record
        self.onSave = onSave
        _title = State(initialValue: record.title)
        _startTime = State(initialValue: record.startTime)
        _endTime = State(initialValue: record.endTime)
        _comment = State(initialValue: record.comment)
    }

    private var validationMessage: String? {
        let now = Date()
        if startTime > now {
            return "Start date and time can’t be in the future."
        }
        if endTime > now {
            return "End date and time can’t be in the future."
        }
        if endTime < startTime {
            return "End time must be the same as or later than the start time."
        }
        return nil
    }

    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && validationMessage == nil
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Activity") {
                    TextField("Activity name", text: $title)
                }

                Section("Time") {
                    DatePicker(
                        "Started",
                        selection: $startTime,
                        in: ...Date(),
                        displayedComponents: [.date, .hourAndMinute]
                    )
                    .onChange(of: startTime) { oldValue, newValue in
                        let startDateChanged = !Calendar.current.isDate(
                            oldValue,
                            inSameDayAs: newValue
                        )

                        if startDateChanged {
                            endTime = Calendar.current.date(
                                byAdding: .minute,
                                value: 5,
                                to: newValue
                            ) ?? newValue
                        }
                    }

                    DatePicker(
                        "Finished",
                        selection: $endTime,
                        in: ...Date(),
                        displayedComponents: [.date, .hourAndMinute]
                    )

                    if let validationMessage {
                        Label(
                            validationMessage,
                            systemImage: "exclamationmark.triangle.fill"
                        )
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .fixedSize(horizontal: false, vertical: true)
                    }
                }

                Section("Comment") {
                    TextEditor(text: $comment)
                        .frame(minHeight: 110)
                }
            }
            .navigationTitle("Edit activity")
            .navigationBarTitleDisplayMode(.inline)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                HStack(spacing: 12) {
                    Button {
                        dismiss()
                    } label: {
                        Text("Cancel")
                            .font(.headline)
                            .foregroundStyle(.primary)
                            .frame(width: 92, height: 48)
                            .background(.gray.opacity(0.16), in: RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)

                    Button {
                        let updatedRecord = ActivityRecord(
                            id: record.id,
                            number: record.number,
                            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
                            comment: comment.trimmingCharacters(in: .whitespacesAndNewlines),
                            startTime: startTime,
                            endTime: endTime
                        )
                        onSave(updatedRecord)
                        dismiss()
                    } label: {
                        Text("Save Changes")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .background(
                                canSave ? Color.accentColor : Color.gray,
                                in: RoundedRectangle(cornerRadius: 12)
                            )
                    }
                    .buttonStyle(.plain)
                    .disabled(!canSave)
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 8)
                .background(.regularMaterial)
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }
}
