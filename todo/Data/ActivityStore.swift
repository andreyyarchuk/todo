import Foundation
import GRDB
import CryptoKit

final class ActivityStore {
    private static let recordsStorageKey = "activityRecords"
    private static let migrationKey = "activityRecordsMigratedToSQLite"
    private static let debugFixturesHashKey = "debugActivityFixturesHash"

    private let database: DatabaseQueue
    private let fileURL: URL
    private let userDefaults: UserDefaults

    var databaseURL: URL {
        fileURL
    }

    init(userDefaults: UserDefaults = .standard) throws {
        self.userDefaults = userDefaults

        let appSupport = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let appDirectory = appSupport.appendingPathComponent("ToDo", isDirectory: true)
        try FileManager.default.createDirectory(
            at: appDirectory,
            withIntermediateDirectories: true
        )

        let databaseURL = appDirectory.appendingPathComponent("activities.sqlite")
        fileURL = databaseURL
        database = try DatabaseQueue(path: databaseURL.path)

        var migrator = DatabaseMigrator()
        migrator.registerMigration("v1-create-activity-tables") { db in
            try db.create(table: "activity_records") { table in
                table.column("id", .text).primaryKey()
                table.column("number", .integer).notNull()
                table.column("title", .text).notNull()
                table.column("comment", .text).notNull().defaults(to: "")
                table.column("start_at", .double).notNull()
                table.column("end_at", .double).notNull()
                table.column("created_at", .double).notNull()
                table.column("updated_at", .double).notNull()
            }

            try db.create(index: "activity_records_start_at", on: "activity_records", columns: ["start_at"])

            try db.create(table: "active_activity") { table in
                table.column("id", .integer).primaryKey()
                table.column("number", .integer).notNull()
                table.column("title", .text).notNull()
                table.column("comment", .text).notNull().defaults(to: "")
                table.column("start_at", .double).notNull()
            }
        }
        try migrator.migrate(database)
        try migrateLegacyRecords()

        #if DEBUG
        try seedDebugRecordsIfNeeded()
        #endif
    }

    func fetchRecords(on date: Date) throws -> [ActivityRecord] {
        guard let interval = Calendar.current.dateInterval(of: .day, for: date) else { return [] }
        return try fetchRecords(from: interval.start, to: interval.end)
    }

    func fetchRecords(from start: Date, to end: Date) throws -> [ActivityRecord] {
        try database.read { db in
            let rows = try Row.fetchAll(
                db,
                sql: """
                SELECT id, number, title, comment, start_at, end_at
                FROM activity_records
                WHERE start_at >= ? AND start_at < ?
                ORDER BY start_at DESC, number DESC
                """,
                arguments: [start.timeIntervalSince1970, end.timeIntervalSince1970]
            )
            return rows.map(Self.activityRecord(from:))
        }
    }

    func datesWithRecords(inMonthContaining date: Date) throws -> Set<Date> {
        guard let interval = Calendar.current.dateInterval(of: .month, for: date) else { return [] }
        let timestamps: [Double] = try database.read { db in
            try Double.fetchAll(
                db,
                sql: "SELECT DISTINCT start_at FROM activity_records WHERE start_at >= ? AND start_at < ?",
                arguments: [interval.start.timeIntervalSince1970, interval.end.timeIntervalSince1970]
            )
        }
        let calendar = Calendar.current
        return Set(timestamps.map { calendar.startOfDay(for: Date(timeIntervalSince1970: $0)) })
    }

    func nextNumber(on date: Date) throws -> Int {
        guard let interval = Calendar.current.dateInterval(of: .day, for: date) else { return 1 }
        let count: Int = try database.read { db in
            try Int.fetchOne(
                db,
                sql: "SELECT COUNT(*) FROM activity_records WHERE start_at >= ? AND start_at < ?",
                arguments: [interval.start.timeIntervalSince1970, interval.end.timeIntervalSince1970]
            ) ?? 0
        }
        return count + 1
    }

    func insert(_ record: ActivityRecord) throws {
        let timestamp = Date().timeIntervalSince1970
        try database.write { db in
            try db.execute(
                sql: """
                INSERT INTO activity_records (id, number, title, comment, start_at, end_at, created_at, updated_at)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?)
                """,
                arguments: [
                    record.id.uuidString,
                    record.number,
                    record.title,
                    record.comment,
                    record.startTime.timeIntervalSince1970,
                    record.endTime.timeIntervalSince1970,
                    timestamp,
                    timestamp,
                ]
            )
        }
    }

    func update(_ record: ActivityRecord) throws {
        try database.write { db in
            try db.execute(
                sql: """
                UPDATE activity_records
                SET number = ?, title = ?, comment = ?, start_at = ?, end_at = ?, updated_at = ?
                WHERE id = ?
                """,
                arguments: [
                    record.number,
                    record.title,
                    record.comment,
                    record.startTime.timeIntervalSince1970,
                    record.endTime.timeIntervalSince1970,
                    Date().timeIntervalSince1970,
                    record.id.uuidString,
                ]
            )
        }
    }

    func delete(id: UUID) throws {
        try database.write { db in
            try db.execute(sql: "DELETE FROM activity_records WHERE id = ?", arguments: [id.uuidString])
        }
    }

    func fetchActiveActivity() throws -> ActiveActivity? {
        try database.read { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT number, title, comment, start_at FROM active_activity WHERE id = 1") else {
                return nil
            }
            return ActiveActivity(
                number: row["number"],
                title: row["title"],
                comment: row["comment"],
                startTime: Date(timeIntervalSince1970: row["start_at"])
            )
        }
    }

    func saveActiveActivity(_ activity: ActiveActivity?) throws {
        try database.write { db in
            guard let activity else {
                try db.execute(sql: "DELETE FROM active_activity WHERE id = 1")
                return
            }
            try db.execute(
                sql: """
                INSERT OR REPLACE INTO active_activity (id, number, title, comment, start_at)
                VALUES (1, ?, ?, ?, ?)
                """,
                arguments: [
                    activity.number,
                    activity.title,
                    activity.comment,
                    activity.startTime.timeIntervalSince1970,
                ]
            )
        }
    }

    func finish(_ record: ActivityRecord) throws {
        let timestamp = Date().timeIntervalSince1970
        try database.write { db in
            try db.execute(
                sql: """
                INSERT INTO activity_records (id, number, title, comment, start_at, end_at, created_at, updated_at)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?)
                """,
                arguments: [
                    record.id.uuidString,
                    record.number,
                    record.title,
                    record.comment,
                    record.startTime.timeIntervalSince1970,
                    record.endTime.timeIntervalSince1970,
                    timestamp,
                    timestamp,
                ]
            )
            try db.execute(sql: "DELETE FROM active_activity WHERE id = 1")
        }
    }

    private func migrateLegacyRecords() throws {
        guard !userDefaults.bool(forKey: Self.migrationKey) else { return }

        guard let data = userDefaults.data(forKey: Self.recordsStorageKey) else {
            userDefaults.set(true, forKey: Self.migrationKey)
            return
        }

        let legacyRecords = try JSONDecoder().decode([ActivityRecord].self, from: data)
        try database.write { db in
            let timestamp = Date().timeIntervalSince1970
            for record in legacyRecords {
                try db.execute(
                    sql: """
                    INSERT OR IGNORE INTO activity_records (id, number, title, comment, start_at, end_at, created_at, updated_at)
                    VALUES (?, ?, ?, ?, ?, ?, ?, ?)
                    """,
                    arguments: [
                        record.id.uuidString,
                        record.number,
                        record.title,
                        record.comment,
                        record.startTime.timeIntervalSince1970,
                        record.endTime.timeIntervalSince1970,
                        timestamp,
                        timestamp,
                    ]
                )
            }
        }
        userDefaults.set(true, forKey: Self.migrationKey)
    }

    nonisolated private static func activityRecord(from row: Row) -> ActivityRecord {
        let id = UUID(uuidString: row["id"]) ?? UUID()
        return ActivityRecord(
            id: id,
            number: row["number"],
            title: row["title"],
            comment: row["comment"],
            startTime: Date(timeIntervalSince1970: row["start_at"]),
            endTime: Date(timeIntervalSince1970: row["end_at"])
        )
    }

    #if DEBUG
    private struct DebugRecord: Decodable {
        let id: String
        let number: Int
        let title: String
        let comment: String
        let date: String
        let startMinute: Int
        let endMinute: Int
    }

    private func seedDebugRecordsIfNeeded() throws {
        guard let url = Bundle.main.url(forResource: "activities", withExtension: "json")
                ?? Bundle.main.url(forResource: "activities", withExtension: "json", subdirectory: "DebugData"),
              let data = try? Data(contentsOf: url)
        else { return }

        let dataHash = SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
        guard userDefaults.string(forKey: Self.debugFixturesHashKey) != dataHash,
              let entries = try? JSONDecoder().decode([DebugRecord].self, from: data)
        else { return }

        let calendar = Calendar.current
        func dateTime(day: String, minuteOfDay: Int) -> Date? {
            let parts = day.split(separator: "-").compactMap { Int($0) }
            guard parts.count == 3 else { return nil }
            return calendar.date(from: DateComponents(
                year: parts[0],
                month: parts[1],
                day: parts[2],
                hour: minuteOfDay / 60,
                minute: minuteOfDay % 60
            ))
        }
        let records = entries.compactMap { entry -> ActivityRecord? in
            guard let id = UUID(uuidString: entry.id),
                  let start = dateTime(day: entry.date, minuteOfDay: entry.startMinute),
                  let end = dateTime(day: entry.date, minuteOfDay: entry.endMinute)
            else { return nil }
            return ActivityRecord(
                id: id,
                number: entry.number,
                title: entry.title,
                comment: entry.comment,
                startTime: start,
                endTime: end
            )
        }

        try database.write { db in
            let timestamp = Date().timeIntervalSince1970
            for record in records {
                try db.execute(
                    sql: """
                    INSERT OR IGNORE INTO activity_records (id, number, title, comment, start_at, end_at, created_at, updated_at)
                    VALUES (?, ?, ?, ?, ?, ?, ?, ?)
                    """,
                    arguments: [
                        record.id.uuidString,
                        record.number,
                        record.title,
                        record.comment,
                        record.startTime.timeIntervalSince1970,
                        record.endTime.timeIntervalSince1970,
                        timestamp,
                        timestamp,
                    ]
                )
            }
        }
        userDefaults.set(dataHash, forKey: Self.debugFixturesHashKey)
    }
    #endif
}
