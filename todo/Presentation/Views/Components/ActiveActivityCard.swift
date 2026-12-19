import SwiftUI

struct ActiveActivityCard: View {
    let activity: ActiveActivity
    @Binding var comment: String
    let onCancel: () -> Void
    let onFinish: () -> Void

    var body: some View {
        VStack(spacing: AppStyle.cardSpacing) {
            Text("Currently in progress")
                .font(.headline)
                .foregroundStyle(.secondary)

            Text(activity.title)
                .font(.title2)
                .bold()

            Text("Started: \(activity.startTime.formatted(date: .omitted, time: .shortened))")
                .foregroundStyle(.secondary)

            TimelineView(.periodic(from: .now, by: 1)) { context in
                Text(ActivityRecord.formatDuration(from: activity.startTime, to: context.date))
                    .font(.title3.monospacedDigit())
                    .foregroundStyle(.blue)
            }

            Text("Entry #\(activity.number)")
                .font(.caption)
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 6) {
                Text("Comment")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                TextEditor(text: $comment)
                    .frame(minHeight: 70, maxHeight: 110)
                    .padding(4)
                    .overlay {
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(.secondary.opacity(0.25))
                    }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            GeometryReader { geometry in
                let spacing: CGFloat = 8
                let availableWidth = geometry.size.width - spacing

                HStack(spacing: spacing) {
                    Button(action: onCancel) {
                        Image(systemName: "trash")
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel("Cancel activity")
                    .buttonStyle(.borderedProminent)
                    .tint(AppStyle.cancelTint)
                    .frame(width: availableWidth / 4)

                    Button(action: onFinish) {
                        Label("Finish", systemImage: "checkmark")
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(AppStyle.finishTint)
                    .frame(width: availableWidth * 3 / 4)
                }
            }
            .frame(height: 50)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: AppStyle.cardCornerRadius))
    }
}
