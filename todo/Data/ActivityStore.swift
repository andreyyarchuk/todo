import Foundation

final class ActivityStore {
    private let recordsStorageKey = "activityRecords"
    private let userDefaults: UserDefaults

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    func loadRecords() -> [ActivityRecord] {
        if let data = userDefaults.data(forKey: recordsStorageKey),
           let savedRecords = try? JSONDecoder().decode([ActivityRecord].self, from: data) {
            return savedRecords
        }

        #if DEBUG
        return loadDebugRecords()
        #else
        return []
        #endif
    }

    func saveRecords(_ records: [ActivityRecord]) {
        guard let data = try? JSONEncoder().encode(records) else { return }
        userDefaults.set(data, forKey: recordsStorageKey)
    }

    #if DEBUG
    private struct DebugRecord: Decodable {
        let number: Int
        let title: String
        let comment: String
        let startMinute: Int
        let endMinute: Int
    }

    private func loadDebugRecords() -> [ActivityRecord] {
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
}
