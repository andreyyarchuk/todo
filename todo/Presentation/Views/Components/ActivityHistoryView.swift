import SwiftUI

struct ActivityHistoryView: View {
    let records: [ActivityRecord]
    let onDelete: (ActivityRecord) -> Void
    let onEdit: (ActivityRecord) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AppStyle.cardSpacing) {
            Text("Today's history")
                .font(.headline)

            if records.isEmpty {
                Text("No entries yet. Start your first activity!")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            } else {
                ForEach(records) { record in
                    ActivityRecordRow(record: record) {
                        onDelete(record)
                    } onEdit: {
                        onEdit(record)
                    }
                    Divider()
                }
            }
        }
    }
}
