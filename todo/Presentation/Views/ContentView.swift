
import SwiftUI

struct ContentView: View {
    @State private var activityName = ""
    @State private var activityComment = ""
    @State private var activeActivity: ActiveActivity?
    #if DEBUG
    @State private var records = Self.loadInitialRecords()
    #else
    @State private var records = Self.loadInitialRecords()
    #endif

    private static let recordsStorageKey = "activityRecords"

    private static func loadInitialRecords() -> [ActivityRecord] {
        if let data = UserDefaults.standard.data(forKey: recordsStorageKey),
           let savedRecords = try? JSONDecoder().decode([ActivityRecord].self, from: data) {
            return savedRecords
        }

        #if DEBUG
        return loadDebugRecords()
        #else
        return []
        #endif
    }

    #if DEBUG
    private struct DebugRecord: Decodable {
        let number: Int
        let title: String
        let comment: String
        let startMinute: Int
        let endMinute: Int
    }

    private static func loadDebugRecords() -> [ActivityRecord] {
        guard
            let url = Bundle.main.url(forResource: "activities", withExtension: "json")
                ?? Bundle.main.url(
                    forResource: "activities",
                    withExtension: "json",
                    subdirectory: "DebugData"
                ),
            let data = try? Data(contentsOf: url),
            let entries = try? JSONDecoder().decode([DebugRecord].self, from: data)
        else {
            return []
        }

        let calendar = Calendar.current
        let today = calendar.dateComponents([.year, .month, .day], from: Date())

        func time(_ minuteOfDay: Int) -> Date {
            calendar.date(from: DateComponents(
                year: today.year,
                month: today.month,
                day: today.day,
                hour: minuteOfDay / 60,
                minute: minuteOfDay % 60
            )) ?? Date()
        }

        return entries.map { entry in
            ActivityRecord(
                number: entry.number,
                title: entry.title,
                comment: entry.comment,
                startTime: time(entry.startMinute),
                endTime: time(entry.endMinute)
            )
        }
    }
    #endif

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
            VStack(spacing: 20) {
                Text("todo")
                    .font(.system(size: 38, weight: .black, design: .rounded))
                    .italic()
                    .tracking(-1.5)
                    .frame(maxWidth: .infinity)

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
                .padding(14)
                .background(.regularMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .padding(.top, 60)

                ScrollView {
                    VStack(spacing: 20) {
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

                                TimelineView(.periodic(from: .now, by: 1)) { context in
                                    Text(ActivityRecord.formatDuration(
                                        from: active.startTime,
                                        to: context.date
                                    ))
                                    .font(.title3.monospacedDigit())
                                    .foregroundStyle(.blue)
                                }

                                Text("Entry #\(active.number)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)

                                VStack(alignment: .leading, spacing: 6) {
                                    Text("Comment")
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)

                                    TextEditor(text: $activityComment)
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
                                        Button {
                                            activityComment = ""
                                            activeActivity = nil
                                        } label: {
                                            Image(systemName: "trash")
                                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                                .contentShape(Rectangle())
                                        }
                                        .accessibilityLabel("Cancel activity")
                                        .buttonStyle(.borderedProminent)
                                        .tint(.red)
                                        .frame(width: availableWidth / 4)

                                        Button {
                                            let record = ActivityRecord(
                                                number: active.number,
                                                title: active.title,
                                                comment: activityComment.trimmingCharacters(
                                                    in: .whitespacesAndNewlines
                                                ),
                                                startTime: active.startTime,
                                                endTime: Date()
                                            )

                                            records.append(record)
                                            activityComment = ""
                                            activeActivity = nil
                                        } label: {
                                            Label("Finish", systemImage: "checkmark")
                                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                        }
                                        .buttonStyle(.borderedProminent)
                                        .tint(.green)
                                        .frame(width: availableWidth * 3 / 4)
                                    }
                                }
                                .frame(height: 50)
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

                                        if !record.comment.isEmpty {
                                            Text(record.comment)
                                                .font(.body)
                                                .foregroundStyle(.secondary)
                                                .fixedSize(horizontal: false, vertical: true)
                                        }
                                    }

                                    Divider()
                                }
                            }
                        }
                    }
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .padding(.horizontal)
            .padding(.top, 14)
            .onChange(of: records) { _, updatedRecords in
                guard let data = try? JSONEncoder().encode(updatedRecords) else { return }
                UserDefaults.standard.set(data, forKey: Self.recordsStorageKey)
            }
        }
    }
}

#Preview {
    ContentView()
}
