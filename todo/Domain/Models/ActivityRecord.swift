import Foundation

struct ActivityRecord: Identifiable, Codable, Equatable {
    var id: UUID
    let number: Int
    let title: String
    let comment: String
    let startTime: Date
    let endTime: Date

    nonisolated init(
        id: UUID = UUID(),
        number: Int,
        title: String,
        comment: String,
        startTime: Date,
        endTime: Date
    ) {
        self.id = id
        self.number = number
        self.title = title
        self.comment = comment
        self.startTime = startTime
        self.endTime = endTime
    }

    private enum CodingKeys: String, CodingKey {
        case id, number, title, comment, startTime, endTime
    }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        id = try values.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        number = try values.decode(Int.self, forKey: .number)
        title = try values.decode(String.self, forKey: .title)
        comment = try values.decode(String.self, forKey: .comment)
        startTime = try values.decode(Date.self, forKey: .startTime)
        endTime = try values.decode(Date.self, forKey: .endTime)
    }

    var duration: String {
        Self.formatDuration(from: startTime, to: endTime)
    }

    static func formatDuration(from startTime: Date, to endTime: Date) -> String {
        let startMinute = Int(startTime.timeIntervalSince1970 / 60)
        let endMinute = Int(endTime.timeIntervalSince1970 / 60)
        let totalMinutes = max(0, endMinute - startMinute)
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60

        if hours > 0 {
            return "\(hours) hr \(minutes) min"
        } else if minutes > 0 {
            return "\(minutes) min"
        } else {
            return "0 min"
        }
    }
}
