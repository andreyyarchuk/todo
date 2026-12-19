import SwiftUI

struct ActivityRecordRow: View {
    let record: ActivityRecord
    let onDelete: () -> Void
    let onEdit: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("#\(record.number)  \(record.title)")
                    .font(.headline)

                Spacer()

                VStack(spacing: 2) {
                    Text(record.duration)
                        .font(.subheadline)
                        .foregroundStyle(.blue)

                    Button(action: onDelete) {
                        Image(systemName: "trash")
                            .foregroundStyle(.gray)
                            .frame(width: 44, height: 40)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Delete entry #\(record.number)")

                    Button(action: onEdit) {
                        Image(systemName: "pencil")
                            .foregroundStyle(.gray)
                            .frame(width: 44, height: 40)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Edit entry #\(record.number)")
                }
            }

            Text(
                "\(record.startTime.formatted(date: .omitted, time: .shortened)) – \(record.endTime.formatted(date: .omitted, time: .shortened))"
            )
            .font(.caption)
            .foregroundStyle(.secondary)

            if !record.comment.isEmpty {
                Text(record.comment)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
