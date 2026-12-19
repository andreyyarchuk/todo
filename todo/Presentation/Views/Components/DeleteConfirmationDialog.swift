import SwiftUI

struct DeleteConfirmationDialog: View {
    let recordTitle: String
    let onConfirm: () -> Void
    let onCancel: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.35)
                .ignoresSafeArea()

            VStack(spacing: 18) {
                Image(systemName: "trash.fill")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(.red)
                    .frame(width: 58, height: 58)
                    .background(.red.opacity(0.12), in: Circle())

                VStack(spacing: 8) {
                    Text("Delete this entry?")
                        .font(.headline)
                        .multilineTextAlignment(.center)

                    Text("Are you sure you want to delete “\(recordTitle)”? This can’t be undone.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }

                HStack(spacing: 12) {
                    Button(action: onConfirm) {
                        Text("Yes")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(width: 84, height: 48)
                            .background(.red, in: RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)

                    Button(action: onCancel) {
                        Text("No")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .background(.blue, in: RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(24)
            .frame(maxWidth: 340)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 24))
            .shadow(color: .black.opacity(0.2), radius: 24, y: 12)
            .padding(28)
        }
        .accessibilityAddTraits(.isModal)
    }
}
