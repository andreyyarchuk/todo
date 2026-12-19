import SwiftUI

struct ActivityHistoryView: View {
    let records: [ActivityRecord]
    let title: String
    let subtitle: String?
    let emptyMessage: String
    let onDelete: (ActivityRecord) -> Void
    let onEdit: (ActivityRecord) -> Void
    let onToday: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AppStyle.cardSpacing) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                    if let subtitle {
                        Text(subtitle)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Spacer()

                if subtitle != nil {
                    Button("Today", action: onToday)
                        .font(.subheadline.weight(.semibold))
                }
            }

            if records.isEmpty {
                Text(emptyMessage)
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
