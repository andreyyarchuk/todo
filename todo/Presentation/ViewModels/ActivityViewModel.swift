import Combine
import Foundation

@MainActor
final class ActivityViewModel: ObservableObject {
    @Published var activityName = ""
    @Published var activityComment = "" {
        didSet { persistActiveComment() }
    }
    @Published private(set) var activeActivity: ActiveActivity?
    @Published private(set) var records: [ActivityRecord] = []
    @Published private(set) var selectedDate = Calendar.current.startOfDay(for: Date())
    @Published private(set) var calendarActivityDays: Set<Date> = []
    @Published var errorMessage: String?

    private var store: ActivityStore?

    init() {
        do {
            let store = try ActivityStore()
            self.store = store
            self.records = try store.fetchRecords(on: selectedDate)
            self.activeActivity = try store.fetchActiveActivity()
            self.activityComment = self.activeActivity?.comment ?? ""
            self.calendarActivityDays = try store.datesWithRecords(inMonthContaining: selectedDate)
        } catch {
            self.store = nil
            self.errorMessage = "Could not open the local database: \(error.localizedDescription)"
        }
    }

    var isShowingToday: Bool {
        Calendar.current.isDateInToday(selectedDate)
    }

    var selectedDayTitle: String {
        if isShowingToday { return "Today's history" }
        return selectedDate.formatted(date: .complete, time: .omitted)
    }

    var selectedDayAge: String? {
        guard !isShowingToday else { return nil }
        let today = Calendar.current.startOfDay(for: Date())
        let days = Calendar.current.dateComponents([.day], from: selectedDate, to: today).day ?? 0
        if days == 1 { return "Yesterday" }
        return "\(days) days ago"
    }

    func startActivity() {
        guard isShowingToday, activeActivity == nil else { return }
        let title = activityName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty, let store else { return }

        do {
            let activity = ActiveActivity(
                number: try store.nextNumber(on: Date()),
                title: title,
                startTime: Date()
            )
            try store.saveActiveActivity(activity)
            activeActivity = activity
            activityName = ""
        } catch {
            present(error)
        }
    }

    func cancelActivity() {
        do {
            try store?.saveActiveActivity(nil)
            activeActivity = nil
            activityComment = ""
        } catch {
            present(error)
        }
    }

    func finishActivity() {
        guard let active = activeActivity, let store else { return }

        let record = ActivityRecord(
            number: active.number,
            title: active.title,
            comment: activityComment.trimmingCharacters(in: .whitespacesAndNewlines),
            startTime: active.startTime,
            endTime: Date()
        )

        do {
            try store.finish(record)
            activeActivity = nil
            activityComment = ""
            if !Calendar.current.isDate(selectedDate, inSameDayAs: record.startTime) {
                selectedDate = Calendar.current.startOfDay(for: record.startTime)
            }
            refreshSelectedDay()
            refreshCalendarDays(for: selectedDate)
        } catch {
            present(error)
        }
    }

    func deleteRecord(id: UUID) {
        guard let store else { return }
        do {
            try store.delete(id: id)
            refreshSelectedDay()
            refreshCalendarDays(for: selectedDate)
        } catch {
            present(error)
        }
    }

    func updateRecord(_ updatedRecord: ActivityRecord) {
        guard let store else { return }
        do {
            try store.update(updatedRecord)
            refreshSelectedDay()
            refreshCalendarDays(for: selectedDate)
        } catch {
            present(error)
        }
    }

    func selectDate(_ date: Date) {
        selectedDate = Calendar.current.startOfDay(for: date)
        refreshSelectedDay()
        refreshCalendarDays(for: selectedDate)
    }

    func showToday() {
        selectDate(Date())
    }

    func refreshCalendarDays(for month: Date) {
        guard let store else { return }
        do {
            calendarActivityDays = try store.datesWithRecords(inMonthContaining: month)
        } catch {
            present(error)
        }
    }

    private func refreshSelectedDay() {
        guard let store else { return }
        do {
            records = try store.fetchRecords(on: selectedDate)
        } catch {
            present(error)
        }
    }

    private func persistActiveComment() {
        guard let activeActivity, let store else { return }
        let updated = ActiveActivity(
            number: activeActivity.number,
            title: activeActivity.title,
            comment: activityComment,
            startTime: activeActivity.startTime
        )
        do {
            try store.saveActiveActivity(updated)
            self.activeActivity = updated
        } catch {
            present(error)
        }
    }

    private func present(_ error: Error) {
        errorMessage = error.localizedDescription
    }
}
