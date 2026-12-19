import SwiftUI

struct ActivityComposerView: View {
    @Binding var activityName: String
    let isActivityActive: Bool
    let onStart: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AppStyle.sectionSpacing) {
            Text("New activity")
                .font(.headline)

            TextField("What are you going to do?", text: $activityName)
                .textFieldStyle(.roundedBorder)
                .disabled(isActivityActive)

            if !isActivityActive {
                Button(action: onStart) {
                    Label("Start", systemImage: "play.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(activityName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .padding(AppStyle.cardPadding)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: AppStyle.cardCornerRadius))
        .padding(.top, AppStyle.composerTopInset)
    }
}
