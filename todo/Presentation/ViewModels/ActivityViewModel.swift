import Combine
import Foundation

@MainActor
final class ActivityViewModel: ObservableObject {
    @Published var activityName = ""
    @Published var activityComment = ""
    @Published private(set) var activeActivity: ActiveActivity?
    @Published private(set) var records: [ActivityRecord]

    private let store: ActivityStore

    init(store: ActivityStore = ActivityStore()) {
        self.store = store
        self.records = store.loadRecords()
    }

    var todayRecords: [ActivityRecord] {
        records.filter { Calendar.current.isDateInToday($0.startTime) }
            .sorted { $0.startTime > $1.startTime }
    }

    private var nextNumber: Int {
        todayRecords.count + 1
    }

    func startActivity() {
        let title = activityName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty, activeActivity == nil else { return }

        activeActivity = ActiveActivity(
            number: nextNumber,
            title: title,
            startTime: Date()
        )
        activityName = ""
    }

    func cancelActivity() {
        activeActivity = nil
        activityComment = ""
    }

    func finishActivity() {
        guard let active = activeActivity else { return }

        let record = ActivityRecord(
            number: active.number,
            title: active.title,
            comment: activityComment.trimmingCharacters(in: .whitespacesAndNewlines),
            startTime: active.startTime,
            endTime: Date()
        )

        records.append(record)
        store.saveRecords(records)
        cancelActivity()
    }

    func deleteRecord(id: UUID) {
        records.removeAll { $0.id == id }
        store.saveRecords(records)
    }

    func updateRecord(_ updatedRecord: ActivityRecord) {
        guard let index = records.firstIndex(where: { $0.id == updatedRecord.id }) else { return }
        records[index] = updatedRecord
        store.saveRecords(records)
    }
}
