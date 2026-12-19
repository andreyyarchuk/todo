
import SwiftUI

struct ActivityRecord: Identifiable {
    let id = UUID()
    let number: Int
    let title: String
    let startTime: Date
    let endTime: Date

    var duration: String {
        let seconds = Int(endTime.timeIntervalSince(startTime))
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60

        if hours > 0 {
            return "\(hours) hr \(minutes) min"
        } else {
            return "\(minutes) min"
        }
    }
}

struct ActiveActivity {
    let number: Int
    let title: String
    let startTime: Date
}

struct ContentView: View {
    @State private var activityName = ""
    @State private var activeActivity: ActiveActivity?
    @State private var records: [ActivityRecord] = []

    private var todayRecords: [ActivityRecord] {
        records.filter {
            Calendar.current.isDateInToday($0.startTime)
        }
        .sorted { $0.startTime > $1.startTime }
    }

    private var nextNumber: Int {
        records.filter {
            Calendar.current.isDateInToday($0.startTime)
        }.count + 1
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {

                VStack(alignment: .leading, spacing: 8) {
                    Text("New activity")
                        .font(.headline)

                    TextField("What are you going to do?", text: $activityName)
                        .textFieldStyle(.roundedBorder)
                        .disabled(activeActivity != nil)

                    if activeActivity == nil {
                        Button {
                            let name = activityName.trimmingCharacters(
                                in: .whitespacesAndNewlines
                            )

                            guard !name.isEmpty else { return }

                            activeActivity = ActiveActivity(
                                number: nextNumber,
                                title: name,
                                startTime: Date()
                            )

                            activityName = ""
                        } label: {
                            Label("Start", systemImage: "play.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(activityName.trimmingCharacters(
                            in: .whitespacesAndNewlines
                        ).isEmpty)
                    }
                }

                if let active = activeActivity {
                    VStack(spacing: 12) {
                        Text("Currently in progress")
                            .font(.headline)
                            .foregroundStyle(.secondary)

                        Text(active.title)
                            .font(.title2)
                            .bold()

                        Text("Started: \(active.startTime.formatted(date: .omitted, time: .shortened))")
                            .foregroundStyle(.secondary)

                        Text("Entry #\(active.number)")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        Button(role: .destructive) {
                            let record = ActivityRecord(
                                number: active.number,
                                title: active.title,
                                startTime: active.startTime,
                                endTime: Date()
                            )

                            records.append(record)
                            activeActivity = nil
                        } label: {
                            Label("Finish", systemImage: "stop.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.red)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(.regularMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("Today's history")
                        .font(.headline)

                    if todayRecords.isEmpty {
                        Text("No entries yet. Start your first activity!")
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding()
                    } else {
                        ForEach(todayRecords) { record in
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
                            }

                            Divider()
                        }
                    }
                }

                Spacer()
            }
            .padding()
            .navigationTitle("todo")
        }
    }
}

#Preview {
    ContentView()
}
