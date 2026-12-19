import SwiftUI

struct ActivityRecordRow: View {
    let record: ActivityRecord

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("#\(record.number)  \(record.title)")
                    .font(.headline)

                Spacer()

                Text(record.duration)
                    .font(.subheadline)
                    .foregroundStyle(.blue)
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
